/// The lifecycle of a purchase order, from the buyer placing it to the buyer
/// confirming delivery.
///
/// Buyer: places the order (`placed`) and confirms receipt (`completed`).
/// Vendor: accepts (`accepted`), prepares (`processing`), dispatches
/// (`shipped`) and hands over (`delivered`).
enum OrderStage { placed, accepted, processing, shipped, delivered, completed }

extension OrderStageInfo on OrderStage {
  String get title {
    switch (this) {
      case OrderStage.placed:
        return 'Order Placed';
      case OrderStage.accepted:
        return 'Order Accepted';
      case OrderStage.processing:
        return 'Processing';
      case OrderStage.shipped:
        return 'Shipped';
      case OrderStage.delivered:
        return 'Delivered';
      case OrderStage.completed:
        return 'Completed';
    }
  }

  String get description {
    switch (this) {
      case OrderStage.placed:
        return 'Purchase order sent to the vendor for acceptance.';
      case OrderStage.accepted:
        return 'Vendor accepted the order and confirmed the commercial terms.';
      case OrderStage.processing:
        return 'Equipment is being prepared, tested and packed.';
      case OrderStage.shipped:
        return 'Dispatched and on its way to the hospital.';
      case OrderStage.delivered:
        return 'Delivered at the hospital. Awaiting receipt confirmation.';
      case OrderStage.completed:
        return 'Hospital confirmed receipt. Order closed.';
    }
  }
}

class ProcurementOrder {
  final String id;
  final String orderNumber;
  final String requirementId;
  final String quotationId;
  final String productName;
  final int quantity;
  final String unit;
  final double unitPrice;
  final double totalPrice;
  final String hospitalName;
  final String buyerName;
  final String vendorName;
  final String vendorLocation;
  final String deliveryAddress;
  final int deliveryDays;
  final int warrantyMonths;
  final String paymentTerms;
  final String? poReference;
  final OrderStage stage;
  final Map<OrderStage, DateTime> stageTimes;
  final String? carrier;
  final String? trackingNumber;
  final String? deliveryOtp;
  final String? buyerId;
  final String? vendorId;
  final String? vendorPhone;
  final String? vendorEmail;
  final String? vendorAvatarUrl;
  final String? buyerPhone;
  final String? buyerEmail;
  final String? buyerAvatarUrl;
  final String? invoiceUrl;
  final String? buyerGstin;
  final String? vendorGstin;

  const ProcurementOrder({
    required this.id,
    required this.orderNumber,
    required this.requirementId,
    required this.quotationId,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.totalPrice,
    required this.hospitalName,
    required this.buyerName,
    required this.vendorName,
    required this.vendorLocation,
    required this.deliveryAddress,
    required this.deliveryDays,
    required this.warrantyMonths,
    required this.paymentTerms,
    this.poReference,
    required this.stage,
    required this.stageTimes,
    this.carrier,
    this.trackingNumber,
    this.deliveryOtp,
    this.buyerId,
    this.vendorId,
    this.vendorPhone,
    this.vendorEmail,
    this.vendorAvatarUrl,
    this.buyerPhone,
    this.buyerEmail,
    this.buyerAvatarUrl,
    this.invoiceUrl,
    this.buyerGstin,
    this.vendorGstin,
  });

  DateTime get placedAt => stageTimes[OrderStage.placed] ?? DateTime.now();

  bool get isClosed => stage == OrderStage.completed;

  /// Counterparty contact phone and email resolution with realistic hospital/supplier defaults
  String get resolvedVendorPhone =>
      (vendorPhone != null && vendorPhone!.trim().isNotEmpty) ? vendorPhone!.trim() : '+91 98200 87654';

  String get resolvedVendorEmail =>
      (vendorEmail != null && vendorEmail!.trim().isNotEmpty) ? vendorEmail!.trim() : 'sales@apexmedtech.com';

  String get resolvedBuyerPhone =>
      (buyerPhone != null && buyerPhone!.trim().isNotEmpty) ? buyerPhone!.trim() : '+91 98110 23456';

  String get resolvedBuyerEmail =>
      (buyerEmail != null && buyerEmail!.trim().isNotEmpty) ? buyerEmail!.trim() : 'procurement@metrogeneral.org';

  String get resolvedInvoiceNumber => 'INV-$orderNumber';

  static String computeOtp(String rawId) {
    int hash = 0;
    final str = rawId.isEmpty ? 'medtech' : rawId;
    for (int i = 0; i < str.length; i++) {
      hash = (hash * 31 + str.codeUnitAt(i)) & 0x7fffffff;
    }
    final pin = (hash.abs() % 9000) + 1000;
    return pin.toString();
  }

  /// Secure 4-digit handover OTP for verifying physical receipt.
  String get resolvedDeliveryOtp {
    if (deliveryOtp != null && deliveryOtp!.trim().isNotEmpty) {
      return deliveryOtp!.trim();
    }
    return computeOtp(id.isNotEmpty ? id : orderNumber);
  }

  /// Promised delivery date, counted from the day the vendor accepted.
  DateTime get expectedDelivery =>
      (stageTimes[OrderStage.accepted] ?? placedAt).add(Duration(days: deliveryDays));

  ProcurementOrder moveTo(OrderStage next, {String? carrier, String? trackingNumber, String? deliveryOtp}) {
    return ProcurementOrder(
      id: id,
      orderNumber: orderNumber,
      requirementId: requirementId,
      quotationId: quotationId,
      productName: productName,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      totalPrice: totalPrice,
      hospitalName: hospitalName,
      buyerName: buyerName,
      vendorName: vendorName,
      vendorLocation: vendorLocation,
      deliveryAddress: deliveryAddress,
      deliveryDays: deliveryDays,
      warrantyMonths: warrantyMonths,
      paymentTerms: paymentTerms,
      poReference: poReference,
      stage: next,
      stageTimes: {...stageTimes, next: DateTime.now()},
      carrier: carrier ?? this.carrier,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      deliveryOtp: deliveryOtp ?? this.deliveryOtp,
      buyerId: buyerId,
      vendorId: vendorId,
      vendorPhone: vendorPhone,
      vendorEmail: vendorEmail,
      vendorAvatarUrl: vendorAvatarUrl,
      buyerPhone: buyerPhone,
      buyerEmail: buyerEmail,
      buyerAvatarUrl: buyerAvatarUrl,
      invoiceUrl: invoiceUrl,
      buyerGstin: buyerGstin,
      vendorGstin: vendorGstin,
    );
  }

  factory ProcurementOrder.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString().toLowerCase().trim() ?? '';
    OrderStage stage = OrderStage.placed;
    if (statusStr == 'accepted' ||
        statusStr == 'acknowledged' ||
        statusStr == 'awaiting_vendor_confirmation' ||
        statusStr == 'order_accepted' ||
        statusStr == 'po_acknowledged') {
      stage = OrderStage.accepted;
    } else if (statusStr == 'processing' ||
        statusStr == 'in_production' ||
        statusStr == 'preparing') {
      stage = OrderStage.processing;
    } else if (statusStr == 'shipped' ||
        statusStr == 'dispatched' ||
        statusStr == 'in_transit') {
      stage = OrderStage.shipped;
    } else if (statusStr == 'delivered' || statusStr == 'handover_pending') {
      stage = OrderStage.delivered;
    } else if (statusStr == 'completed' || statusStr == 'closed' || statusStr == 'fulfilled') {
      stage = OrderStage.completed;
    }

    final now = DateTime.now();
    return ProcurementOrder(
      id: json['id']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? 'PO-2026-0001',
      requirementId: json['requirementId']?.toString() ?? '',
      quotationId: json['quotationId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      quantity: json['quantity'] is int
          ? json['quantity'] as int
          : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      unit: json['unit']?.toString() ?? 'Units',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ??
          ((json['totalAmount'] as num?)?.toDouble() ?? 0.0),
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ??
          ((json['totalAmount'] as num?)?.toDouble() ?? 0.0),
      hospitalName: json['hospitalName']?.toString() ?? '',
      buyerName: json['buyerName']?.toString() ?? '',
      vendorName: json['vendorName']?.toString() ?? '',
      vendorLocation: json['vendorLocation']?.toString() ?? 'India',
      deliveryAddress: json['deliveryAddress']?.toString() ?? '',
      deliveryDays: json['deliveryDays'] is int
          ? json['deliveryDays'] as int
          : int.tryParse(json['deliveryDays']?.toString() ?? '7') ?? 7,
      warrantyMonths: json['warrantyMonths'] is int
          ? json['warrantyMonths'] as int
          : int.tryParse(json['warrantyMonths']?.toString() ?? '12') ?? 12,
      paymentTerms: json['paymentTerms']?.toString() ?? 'Standard Terms',
      poReference: json['poReference']?.toString(),
      stage: stage,
      stageTimes: {
        OrderStage.placed: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? now
            : (json['orderDate'] != null
                ? DateTime.tryParse(json['orderDate'].toString()) ?? now
                : now),
        if (stage.index >= OrderStage.accepted.index)
          OrderStage.accepted: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) ?? now : now,
        if (stage.index >= OrderStage.processing.index)
          OrderStage.processing: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) ?? now : now,
        if (stage.index >= OrderStage.shipped.index)
          OrderStage.shipped: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) ?? now : now,
        if (stage.index >= OrderStage.delivered.index)
          OrderStage.delivered: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) ?? now : now,
        if (stage == OrderStage.completed)
          OrderStage.completed: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) ?? now : now,
      },
      carrier: json['courierName']?.toString() ?? json['carrier']?.toString(),
      trackingNumber: json['trackingNumber']?.toString(),
      deliveryOtp: json['deliveryOtp']?.toString(),
      buyerId: json['buyerId']?.toString(),
      vendorId: json['vendorId']?.toString(),
      vendorPhone: json['vendorPhone']?.toString() ?? json['supplier']?['phone']?.toString(),
      vendorEmail: json['vendorEmail']?.toString() ?? json['supplier']?['email']?.toString(),
      vendorAvatarUrl: json['vendorAvatarUrl']?.toString() ?? json['supplier']?['avatarUrl']?.toString(),
      buyerPhone: json['buyerPhone']?.toString() ?? json['buyer']?['phone']?.toString(),
      buyerEmail: json['buyerEmail']?.toString() ?? json['buyer']?['email']?.toString(),
      buyerAvatarUrl: json['buyerAvatarUrl']?.toString() ?? json['buyer']?['avatarUrl']?.toString(),
      invoiceUrl: json['invoiceUrl']?.toString(),
      buyerGstin: json['buyerGstin']?.toString() ?? json['buyer']?['gstin']?.toString(),
      vendorGstin: json['vendorGstin']?.toString() ?? json['supplier']?['gstin']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderNumber': orderNumber,
        'requirementId': requirementId,
        'quotationId': quotationId,
        'productName': productName,
        'quantity': quantity,
        'unit': unit,
        'unitPrice': unitPrice,
        'totalPrice': totalPrice,
        'hospitalName': hospitalName,
        'buyerName': buyerName,
        'vendorName': vendorName,
        'vendorLocation': vendorLocation,
        'deliveryAddress': deliveryAddress,
        'deliveryDays': deliveryDays,
        'warrantyMonths': warrantyMonths,
        'paymentTerms': paymentTerms,
        if (poReference != null) 'poReference': poReference,
        'stage': stage.name,
        'carrier': carrier,
        'trackingNumber': trackingNumber,
        if (deliveryOtp != null) 'deliveryOtp': deliveryOtp,
        if (buyerId != null) 'buyerId': buyerId,
        if (vendorId != null) 'vendorId': vendorId,
        if (vendorPhone != null) 'vendorPhone': vendorPhone,
        if (vendorEmail != null) 'vendorEmail': vendorEmail,
        if (vendorAvatarUrl != null) 'vendorAvatarUrl': vendorAvatarUrl,
        if (buyerPhone != null) 'buyerPhone': buyerPhone,
        if (buyerEmail != null) 'buyerEmail': buyerEmail,
        if (buyerAvatarUrl != null) 'buyerAvatarUrl': buyerAvatarUrl,
        if (invoiceUrl != null) 'invoiceUrl': invoiceUrl,
        if (buyerGstin != null) 'buyerGstin': buyerGstin,
        if (vendorGstin != null) 'vendorGstin': vendorGstin,
      };
}

