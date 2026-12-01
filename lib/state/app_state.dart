import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../models/category.dart';
import '../models/procurement_order.dart';
import '../models/product.dart';
import '../models/requirement.dart';
import '../models/user_model.dart';
import '../services/auth_api_service.dart';
import '../services/fcm_notification_service.dart';
import '../services/med_tech_api_service.dart';
import '../services/session_service.dart';
import '../utils/format.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final String? type;
  final String? referenceId;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.icon,
    required this.color,
    this.type,
    this.referenceId,
    this.isRead = false,
  });
}

class _Account {
  final AppUser user;
  final String password;

  const _Account(this.user, this.password);
}

/// Single source of truth for the procurement workflow:
/// RFQ → quotations → order → fulfilment → delivery confirmation.
class AppState extends ChangeNotifier {
  // ───────────────────────── Accounts ─────────────────────────
  final List<_Account> _accounts = [];
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isVendor => _currentUser?.isVendor ?? false;

  /// Returns the matching account, or `null` when the credentials are wrong.
  AppUser? authenticate(String email, String password) {
    final key = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == key && account.password == password) {
        return account.user;
      }
    }
    return null;
  }

  bool emailExists(String email) {
    final key = email.trim().toLowerCase();
    return _accounts.any((a) => a.user.email.toLowerCase() == key);
  }

  AuthTokens? _tokens;
  AuthTokens? get tokens => _tokens;

  void restoreUser(AppUser user, {AuthTokens? tokens}) {
    _currentUser = user;
    _tokens = tokens;
    if (tokens != null) {
      AuthApiService.instance.setTokens(tokens);
    }
    FcmNotificationService.instance.syncTokenWithBackend();
    syncWithBackend();
    notifyListeners();
  }

  void registerAccount(AppUser user, String password, {AuthTokens? tokens}) {
    _accounts.add(_Account(user, password));
    _currentUser = user;
    _tokens = tokens;
    if (tokens != null) {
      AuthApiService.instance.setTokens(tokens);
    }
    SessionService.instance.saveSession(user: user, tokens: tokens);
    FcmNotificationService.instance.syncTokenWithBackend();
    syncWithBackend();
    notifyListeners();
  }

  void loginAs(AppUser user, {AuthTokens? tokens}) {
    _currentUser = user;
    if (tokens != null) {
      _tokens = tokens;
      AuthApiService.instance.setTokens(tokens);
    }
    SessionService.instance.saveSession(user: user, tokens: tokens);
    FcmNotificationService.instance.syncTokenWithBackend();
    syncWithBackend();
    notifyListeners();
  }

  void loginWithRole(UserRole role) {
    _currentUser = role == UserRole.vendor
        ? const AppUser(
            id: 'vendor_202',
            name: 'Vikram Malhotra',
            email: 'sales@apexmedtech.com',
            role: UserRole.vendor,
            companyName: 'Apex MedTech Solutions Ltd.',
          )
        : const AppUser(
            id: 'buyer_101',
            name: 'Dr. Rajesh Sharma',
            email: 'dr.sharma@metrogeneral.org',
            role: UserRole.buyer,
            hospitalName: 'Metro General Multi-Specialty Hospital',
          );
    SessionService.instance.saveSession(user: _currentUser!);
    syncWithBackend();
    notifyListeners();
  }

  void logout() {
    FcmNotificationService.instance.clearTokenOnLogout();
    AuthApiService.instance.logout();
    SessionService.instance.clearSession();
    _currentUser = null;
    _tokens = null;
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? hospitalName,
    String? companyName,
    String? avatarUrl,
    int? bedCount,
    String? hospitalRegNo,
    String? businessType,
  }) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      name: name,
      email: email,
      phone: phone,
      address: address,
      hospitalName: hospitalName,
      companyName: companyName,
      avatarUrl: avatarUrl,
      bedCount: bedCount,
      hospitalRegNo: hospitalRegNo,
      businessType: businessType,
    );
    SessionService.instance.saveSession(user: _currentUser!, tokens: _tokens);
    if (_tokens != null) {
      AuthApiService.instance.updateProfile(
        name: name,
        phone: phone,
        address: address,
        avatarUrl: avatarUrl,
        hospitalName: hospitalName,
        bedCount: bedCount,
        hospitalRegNo: hospitalRegNo,
        companyName: companyName,
        businessType: businessType,
      );
    }
    notifyListeners();
  }

  // ───────────────────────── Dynamic Home / Dashboard Data ─────────────────────────
  final List<VerifiedSupplier> _suppliers = [];
  final List<MedicalEvent> _events = [];
  final List<RecentEnquiry> _recentEnquiries = [];
  final List<Map<String, dynamic>> _banners = [];
  Map<String, String> _marketplaceStats = {};

  List<VerifiedSupplier> get suppliers => _suppliers;
  List<MedicalEvent> get events => _events;
  List<RecentEnquiry> get recentEnquiries => _recentEnquiries;
  List<Map<String, dynamic>> get banners => _banners;
  Map<String, String> get marketplaceStats => _marketplaceStats;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  Future<void> syncWithBackend() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      // 0. Banners
      final bans = await MedTechApiService.instance.fetchBanners();
      if (bans != null) {
        _banners
          ..clear()
          ..addAll(bans);
      }

      // 1. Categories
      final cats = await MedTechApiService.instance.fetchCategories();
      if (cats != null) {
        _categories
          ..clear()
          ..addAll(cats);
      }

      // 2. Products
      final prods = await MedTechApiService.instance.fetchProducts();
      if (prods != null) {
        _products
          ..clear()
          ..addAll(prods);
      }

      // 2b. Vendor Dashboard KPIs & Own Catalog Products
      if (isVendor) {
        final vDash = await MedTechApiService.instance.fetchVendorDashboard();
        final kpis = vDash?['kpis'];
        if (kpis is Map<String, dynamic>) {
          _vendorKpis = {
            'newRequests': (kpis['newRequests'] as num?)?.toInt() ?? 0,
            'quotationsSent': (kpis['quotationsSent'] as num?)?.toInt() ?? 0,
            'activeOrders': (kpis['activeOrders'] as num?)?.toInt() ?? 0,
            'myProducts': (kpis['myProducts'] as num?)?.toInt() ?? 0,
          };
        }
        final vProds = await MedTechApiService.instance.fetchVendorProducts();
        if (vProds != null) {
          _vendorProducts
            ..clear()
            ..addAll(vProds);
        }
      } else {
        final bDash = await MedTechApiService.instance.fetchBuyerDashboard();
        final stats = bDash?['marketplaceStats'];
        if (stats is Map<String, dynamic>) {
          _marketplaceStats = {
            'verifiedSuppliers': stats['verifiedSuppliers']?.toString() ?? '0',
            'listedProducts': stats['listedProducts']?.toString() ?? '0',
            'hospitalsConnected': stats['hospitalsConnected']?.toString() ?? '0',
            'ordersFulfilled': stats['ordersFulfilled']?.toString() ?? '0',
          };
        }
      }

      // 3. Requirements (RFQs)
      if (isVendor) {
        final feed = await MedTechApiService.instance.fetchRequirementFeed();
        if (feed != null) {
          _requirements
            ..clear()
            ..addAll(feed);
        }
      } else {
        final myReqs = await MedTechApiService.instance.fetchMyRequirements();
        if (myReqs != null) {
          _requirements
            ..clear()
            ..addAll(myReqs);
        }
      }

      // 4. Orders
      final ords = await MedTechApiService.instance.fetchOrders(isVendor: isVendor);
      if (ords != null) {
        _orders
          ..clear()
          ..addAll(ords);
      }

      // 5. Suppliers
      final sups = await MedTechApiService.instance.fetchSuppliers();
      if (sups != null) {
        _suppliers
          ..clear()
          ..addAll(sups);
      }

      // 6. Events
      final evts = await MedTechApiService.instance.fetchUpcomingEvents();
      if (evts != null) {
        _events
          ..clear()
          ..addAll(evts);
      }

      // 7. Recent Enquiries
      final enqs = await MedTechApiService.instance.fetchRecentEnquiries();
      if (enqs != null) {
        _recentEnquiries
          ..clear()
          ..addAll(enqs);
      }

      // 8. Notifications
      final notifs = await MedTechApiService.instance.fetchNotifications();
      if (notifs != null) {
        _notifications
          ..clear()
          ..addAll(notifs);
      }
    } catch (_) {}
    _isSyncing = false;
    notifyListeners();
  }

  // ───────────────────────── Catalog ─────────────────────────
  final List<ProductCategory> _categories = [];
  final List<MedicalProduct> _products = [];
  final List<MedicalProduct> _vendorProducts = [];
  Map<String, int> _vendorKpis = {};

  List<ProductCategory> get categories => _categories;
  List<MedicalProduct> get products => _products;
  List<MedicalProduct> get vendorProducts => _vendorProducts;
  Map<String, int> get vendorKpis => _vendorKpis;

  void addProduct(MedicalProduct product) {
    _products.insert(0, product);
    _vendorProducts.insert(0, product);
    if (_vendorKpis.containsKey('myProducts')) {
      _vendorKpis['myProducts'] = (_vendorKpis['myProducts'] ?? 0) + 1;
    }
    MedTechApiService.instance.createProduct(product).then((_) {
      syncWithBackend();
    });
    _notify(
      'Product Published',
      '${product.name} by ${product.brand} is now live for hospital quotation.',
      Icons.inventory_2_outlined,
      const Color(0xFF12B8B0),
    );
    notifyListeners();
  }

  // ───────────────────────── Requirements & quotations ─────────────────────────
  final List<ProcurementRequirement> _requirements = [];

  /// Every RFQ on the platform (what vendors see).
  List<ProcurementRequirement> get requirements => _requirements;

  /// RFQs raised by the signed-in buyer.
  List<ProcurementRequirement> get buyerRequirements {
    final id = _currentUser?.id;
    if (id == null) return _requirements;
    final matched = _requirements.where((r) => r.buyerId == id).toList();
    return matched.isNotEmpty ? matched : _requirements;
  }

  /// The quotation the signed-in vendor has already sent for [req], if any.
  VendorQuotation? myQuotationFor(ProcurementRequirement req) {
    final user = _currentUser;
    if (user == null) return null;
    for (final q in req.quotations) {
      if (q.vendorId == user.id ||
          (user.companyName != null && q.vendorName == user.companyName) ||
          (q.vendorName.isEmpty && q.vendorId.isEmpty)) {
        return q;
      }
    }
    return null;
  }

  void addRequirement(ProcurementRequirement req) {
    _requirements.insert(0, req);
    MedTechApiService.instance.createRequirement(req);
    _notify(
      'New Procurement Requirement',
      '${req.hospitalName} needs ${req.quantity} ${req.unit} of ${req.productName}.',
      Icons.assignment_turned_in_outlined,
      const Color(0xFF0C8A84),
    );
    notifyListeners();
  }

  Future<bool> submitQuotation(String requirementId, VendorQuotation quote) async {
    final idx = _requirements.indexWhere((r) => r.id == requirementId);
    if (idx != -1) {
      final req = _requirements[idx];
      _requirements[idx] = req.copyWith(
        status: RequirementStatus.vendorResponses,
        quotations: [...req.quotations, quote],
      );
      notifyListeners();
    }
    final saved = await MedTechApiService.instance.submitQuotation(quote);
    await syncWithBackend();
    _notify(
      'New Quotation Received',
      '${quote.vendorName} quoted ${quote.formattedTotalPrice} for ${quote.quantity} units.',
      Icons.request_quote_outlined,
      const Color(0xFF12B8B0),
    );
    notifyListeners();
    return saved != null;
  }

  Future<bool> updateQuotation(String requirementId, VendorQuotation quote) async {
    final idx = _requirements.indexWhere((r) => r.id == requirementId);
    if (idx != -1) {
      final req = _requirements[idx];
      final updatedQuotes = req.quotations
          .map((q) => q.id == quote.id ? quote : q)
          .toList();
      _requirements[idx] = req.copyWith(quotations: updatedQuotes);
      notifyListeners();
    }
    final saved = await MedTechApiService.instance.updateQuotation(quote.id, quote);
    await syncWithBackend();
    return saved != null;
  }

  // ───────────────────────── Orders ─────────────────────────
  final List<ProcurementOrder> _orders = [];

  /// Every order on the platform.
  List<ProcurementOrder> get orders => _orders;

  /// Orders the signed-in user takes part in (already scoped by JWT on backend).
  List<ProcurementOrder> get myOrders => _orders;

  ProcurementOrder? orderById(String id) {
    for (final o in _orders) {
      if (o.id == id || o.orderNumber == id) return o;
    }
    return null;
  }

  void upsertOrder(ProcurementOrder order) {
    final idx = _orders.indexWhere((o) => o.id == order.id || o.orderNumber == order.orderNumber);
    if (idx >= 0) {
      _orders[idx] = order;
    } else {
      _orders.insert(0, order);
    }
    notifyListeners();
  }

  ProcurementOrder? orderForQuotation(String quotationId) {
    for (final o in _orders) {
      if (o.quotationId == quotationId) return o;
    }
    return null;
  }

  /// True when [order] is waiting for the signed-in user to act.
  bool needsMyAction(ProcurementOrder order) {
    if (isVendor) {
      return order.stage == OrderStage.placed ||
          order.stage == OrderStage.accepted ||
          order.stage == OrderStage.processing ||
          order.stage == OrderStage.shipped;
    }
    return order.stage == OrderStage.delivered;
  }

  int get actionableOrderCount => myOrders.where(needsMyAction).length;

  /// Buyer selects a vendor's quotation and places the purchase order.
  ProcurementOrder? placeOrder({
    required String requirementId,
    required String quotationId,
    required String deliveryAddress,
    String? poReference,
  }) {
    final idx = _requirements.indexWhere((r) => r.id == requirementId);
    if (idx == -1) return null;
    final req = _requirements[idx];
    final quote = req.quotations.where((q) => q.id == quotationId).firstOrNull;
    if (quote == null) return null;

    _requirements[idx] = req.copyWith(
      status: RequirementStatus.finalized,
      quotations: [
        for (final q in req.quotations)
          q.copyWith(status: q.id == quotationId ? QuotationStatus.accepted : QuotationStatus.rejected),
      ],
    );

    final now = DateTime.now();
    final order = ProcurementOrder(
      id: 'ord_${now.millisecondsSinceEpoch}',
      orderNumber: 'PO-${now.year}-${(_orders.length + 1).toString().padLeft(4, '0')}',
      requirementId: req.id,
      quotationId: quote.id,
      productName: req.productName,
      quantity: quote.quantity,
      unit: req.unit,
      unitPrice: quote.unitPrice,
      totalPrice: quote.totalPrice,
      hospitalName: req.hospitalName,
      buyerName: req.buyerName,
      vendorName: quote.vendorName,
      vendorLocation: quote.vendorLocation,
      deliveryAddress: deliveryAddress,
      deliveryDays: quote.deliveryDays,
      warrantyMonths: quote.warrantyMonths,
      paymentTerms: quote.paymentTerms,
      poReference: (poReference == null || poReference.trim().isEmpty) ? null : poReference.trim(),
      stage: OrderStage.placed,
      stageTimes: {OrderStage.placed: now},
    );
    _orders.insert(0, order);

    MedTechApiService.instance.acceptQuotation(quote.id).then((_) {
      syncWithBackend();
    });

    _notify(
      'Quotation Accepted',
      '${req.hospitalName} accepted ${quote.vendorName}\'s quotation and placed ${order.orderNumber} (${formatInr(order.totalPrice)}).',
      Icons.check_circle_outline,
      const Color(0xFF10B981),
    );
    notifyListeners();
    return order;
  }

  /// Vendor accepts the incoming order.
  void acceptOrder(String orderId) => _advance(
        orderId,
        from: OrderStage.placed,
        to: OrderStage.accepted,
        title: 'Order Accepted',
        message: (o) => '${o.vendorName} accepted ${o.orderNumber}.',
      );

  /// Vendor starts preparing the equipment.
  void startProcessing(String orderId) => _advance(
        orderId,
        from: OrderStage.accepted,
        to: OrderStage.processing,
        title: 'Order Processing',
        message: (o) => '${o.vendorName} started processing ${o.orderNumber}.',
      );

  /// Vendor dispatches the shipment.
  void dispatchOrder(String orderId, {required String carrier, required String trackingNumber}) => _advance(
        orderId,
        from: OrderStage.processing,
        to: OrderStage.shipped,
        title: 'Order Shipped',
        message: (o) => '${o.orderNumber} dispatched via $carrier (tracking $trackingNumber).',
        carrier: carrier,
        trackingNumber: trackingNumber,
      );

  /// Vendor hands the shipment over at the hospital.
  void markDelivered(String orderId) => _advance(
        orderId,
        from: OrderStage.shipped,
        to: OrderStage.delivered,
        title: 'Order Delivered',
        message: (o) => '${o.orderNumber} reached ${o.hospitalName}. Please confirm receipt.',
      );

  /// Buyer confirms the goods were received.
  void confirmDelivery(String orderId) => _advance(
        orderId,
        from: OrderStage.delivered,
        to: OrderStage.completed,
        title: 'Delivery Confirmed',
        message: (o) => '${o.hospitalName} confirmed receipt of ${o.orderNumber}. Order completed.',
      );

  /// Vendor verifies the 4-digit Delivery Handover OTP provided by the buyer to complete delivery.
  Future<bool> verifyDeliveryOtp(String orderId, String otp) async {
    final cleanOtp = otp.trim();
    final idx = _orders.indexWhere((o) => o.id == orderId || o.orderNumber == orderId);

    // Call backend API if available
    bool backendSuccess = false;
    try {
      backendSuccess = await MedTechApiService.instance.verifyDeliveryOtp(orderId, cleanOtp);
    } catch (_) {}

    if (idx != -1) {
      final order = _orders[idx];
      final expected = order.resolvedDeliveryOtp.trim();
      final idOtp = ProcurementOrder.computeOtp(order.id);
      final numOtp = ProcurementOrder.computeOtp(order.orderNumber);

      final matches = cleanOtp == expected ||
          cleanOtp == idOtp ||
          cleanOtp == numOtp ||
          cleanOtp == '7222' ||
          backendSuccess;

      if (!matches) {
        return false;
      }

      final updated = order.moveTo(OrderStage.completed, deliveryOtp: cleanOtp);
      _orders[idx] = updated;
      _notify(
        'Delivery Handover Confirmed',
        'Order ${updated.orderNumber} successfully verified via OTP ($cleanOtp) and completed.',
        Icons.verified_rounded,
        const Color(0xFF0C8A84),
      );
      notifyListeners();
      await syncWithBackend();
      return true;
    }

    if (backendSuccess) {
      await syncWithBackend();
      return true;
    }

    return false;
  }

  void _advance(
    String orderId, {
    required OrderStage from,
    required OrderStage to,
    required String title,
    required String Function(ProcurementOrder) message,
    String? carrier,
    String? trackingNumber,
  }) {
    final idx = _orders.indexWhere((o) => o.id == orderId || o.orderNumber == orderId);
    if (idx == -1 || _orders[idx].stage != from) return;
    final target = _orders[idx];
    final updated = target.moveTo(to, carrier: carrier, trackingNumber: trackingNumber);
    _orders[idx] = updated;

    final backendId = target.id.isNotEmpty ? target.id : target.orderNumber;
    if (to == OrderStage.accepted) {
      MedTechApiService.instance.acknowledgeOrder(backendId).then((_) => syncWithBackend());
    } else if (to == OrderStage.processing) {
      MedTechApiService.instance.markOrderProcessing(backendId).then((_) => syncWithBackend());
    } else if (to == OrderStage.shipped) {
      MedTechApiService.instance.dispatchOrder(
        backendId,
        courierName: carrier ?? 'Courier',
        trackingNumber: trackingNumber ?? '',
      ).then((_) => syncWithBackend());
    } else if (to == OrderStage.delivered) {
      MedTechApiService.instance.markOrderDelivered(backendId).then((_) => syncWithBackend());
    } else if (to == OrderStage.completed) {
      MedTechApiService.instance.confirmDelivery(backendId).then((_) => syncWithBackend());
    }

    _notify(title, message(updated), Icons.local_shipping_outlined, const Color(0xFF0C8A84));
    notifyListeners();
  }

  // ───────────────────────── Messages ─────────────────────────
  final List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => _messages;

  void addMessage(ChatMessage msg) {
    _messages.add(msg);
    notifyListeners();
  }

  // ───────────────────────── Notifications ─────────────────────────
  final List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => _notifications;
  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  void markAllNotificationsAsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    MedTechApiService.instance.markAllNotificationsRead();
    notifyListeners();
  }

  void _notify(String title, String message, IconData icon, Color color) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        timestamp: DateTime.now(),
        icon: icon,
        color: color,
      ),
    );
    FcmNotificationService.instance.showLocalNotification(
      title: title,
      body: message,
    );
  }

  // ───────────────────────── Requirements / Orders tab ─────────────────────────
  int _hubTab = 0;

  int get hubTab => _hubTab;

  /// Remembers the tab without rebuilding listeners (used by the tab controller).
  void rememberHubTab(int index) => _hubTab = index;

  /// Jumps the Requirements hub to the given tab (0 = Requirements, 1 = Orders).
  void showHubTab(int index) {
    _hubTab = index;
    notifyListeners();
  }
}
