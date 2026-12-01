import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/dashboard_models.dart';
import '../models/category.dart';
import '../models/procurement_order.dart';
import '../models/product.dart';
import '../models/requirement.dart';
import '../state/app_state.dart';
import 'auth_api_service.dart';

class MedTechApiService {
  MedTechApiService._();
  static final MedTechApiService instance = MedTechApiService._();

  String get _baseUrl => AuthApiService.instance.baseUrl;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (AuthApiService.instance.currentTokens != null &&
            AuthApiService.instance.currentTokens!.accessToken.isNotEmpty)
          'Authorization': 'Bearer ${AuthApiService.instance.currentTokens!.accessToken}',
      };

  Map<String, dynamic> _tryDecode(String body) {
    try {
      final res = jsonDecode(body);
      if (res is Map<String, dynamic>) return res;
    } catch (_) {}
    return {};
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 1. Categories & Subcategories
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<ProductCategory>?> fetchCategories() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/categories'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => ProductCategory.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 2. Products & Catalog
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<MedicalProduct>?> fetchProducts({
    String? sort,
    String? categoryId,
    String? search,
    double? minPrice,
    double? maxPrice,
    int page = 1,
    int limit = 20,
  }) async {
    final query = <String, String>{
      if (sort != null) 'sort': sort,
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (minPrice != null) 'minPrice': minPrice.toString(),
      if (maxPrice != null) 'maxPrice': maxPrice.toString(),
      'page': page.toString(),
      'limit': limit.toString(),
    };
    final uri = Uri.parse('$_baseUrl/products').replace(queryParameters: query.isEmpty ? null : query);
    try {
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => MedicalProduct.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<MedicalProduct>?> fetchTrendingProducts() async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/products/trending'), headers: _headers).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => MedicalProduct.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<MedicalProduct>?> fetchLatestProducts() async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/products/latest'), headers: _headers).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => MedicalProduct.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<MedicalProduct?> fetchProductById(String id) async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl/products/$id'), headers: _headers).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return MedicalProduct.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<MedicalProduct>?> fetchVendorProducts() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/vendor/products'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list
              .map((e) => MedicalProduct.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<MedicalProduct?> createProduct(MedicalProduct product) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/vendor/products'),
            headers: _headers,
            body: jsonEncode(product.toJson()),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return MedicalProduct.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 3. Hospital RFQs & Quotations
  // ─────────────────────────────────────────────────────────────────────────
  Future<ProcurementRequirement?> createRequirement(ProcurementRequirement req) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/requirements'),
            headers: _headers,
            body: jsonEncode({
              'productName': req.productName,
              'categoryId': req.categoryId,
              'quantity': req.quantity,
              'unit': req.unit,
              if (req.targetPrice != null) 'targetPrice': req.targetPrice,
              'neededByDate': req.neededByDate.toIso8601String(),
              'deliveryLocation': req.deliveryLocation,
              'specifications': req.specifications,
              'attachmentUrl': req.attachmentName,
            }),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return ProcurementRequirement.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<ProcurementRequirement>?> fetchMyRequirements({String? status}) async {
    final query = status != null ? '?status=$status' : '';
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/requirements/my$query'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => ProcurementRequirement.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<ProcurementRequirement>?> fetchRequirementFeed({String? status, String? categoryId}) async {
    final query = <String, String>{
      if (status != null) 'status': status,
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
    };
    final uri = Uri.parse('$_baseUrl/requirements/feed').replace(queryParameters: query.isEmpty ? null : query);
    try {
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => ProcurementRequirement.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<RecentEnquiry>?> fetchRecentEnquiries() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/requirements/recent-enquiries'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => RecentEnquiry.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<VendorQuotation>?> fetchRequirementQuotations(String requirementId) async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/requirements/$requirementId/quotations'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => VendorQuotation.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<VendorQuotation?> submitQuotation(VendorQuotation quote) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/quotations'),
            headers: _headers,
            body: jsonEncode({
              'requirementId': quote.requirementId,
              'unitPrice': quote.unitPrice,
              'quantity': quote.quantity,
              'totalPrice': quote.totalPrice,
              'deliveryDays': quote.deliveryDays,
              'warrantyMonths': quote.warrantyMonths,
              'paymentTerms': quote.paymentTerms,
              'additionalNotes': quote.additionalNotes,
            }),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return VendorQuotation.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<VendorQuotation?> updateQuotation(String quoteId, VendorQuotation quote) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$_baseUrl/quotations/$quoteId'),
            headers: _headers,
            body: jsonEncode({
              'unitPrice': quote.unitPrice,
              'quantity': quote.quantity,
              'totalPrice': quote.totalPrice,
              'deliveryDays': quote.deliveryDays,
              'warrantyMonths': quote.warrantyMonths,
              'paymentTerms': quote.paymentTerms,
              'additionalNotes': quote.additionalNotes,
            }),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return VendorQuotation.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> acceptQuotation(String quoteId) async {
    try {
      final res = await http
          .patch(Uri.parse('$_baseUrl/quotations/$quoteId/accept'), headers: _headers)
          .timeout(const Duration(seconds: 6));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 4. Purchase Orders & Fulfilment
  // ─────────────────────────────────────────────────────────────────────────
  Future<ProcurementOrder?> createOrder({
    required String productId,
    required int quantity,
    required double totalAmount,
    String? quotationId,
    String? requirementId,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/orders'),
            headers: _headers,
            body: jsonEncode({
              'productId': productId,
              'quantity': quantity,
              'totalAmount': totalAmount,
              if (quotationId != null) 'quotationId': quotationId,
              if (requirementId != null) 'requirementId': requirementId,
            }),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return ProcurementOrder.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<ProcurementOrder>?> fetchOrders({bool isVendor = false, String? status}) async {
    final path = isVendor ? 'vendor/orders' : 'orders';
    final query = status != null ? '?status=$status' : '';
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/$path$query'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => ProcurementOrder.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<ProcurementOrder?> fetchOrderById(String orderId) async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/orders/$orderId'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final data = body['data'] as Map<String, dynamic>?;
        if (data != null) {
          return ProcurementOrder.fromJson(data);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> acknowledgeOrder(String orderId) async {
    try {
      final res = await http
          .patch(Uri.parse('$_baseUrl/orders/$orderId/acknowledge'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markOrderProcessing(String orderId) async {
    try {
      final res = await http
          .patch(Uri.parse('$_baseUrl/orders/$orderId/processing'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markOrderDelivered(String orderId) async {
    try {
      final res = await http
          .patch(Uri.parse('$_baseUrl/orders/$orderId/mark-delivered'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> verifyDeliveryOtp(String orderId, String otp) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$_baseUrl/orders/$orderId/verify-delivery-otp'),
            headers: _headers,
            body: jsonEncode({'otp': otp.trim()}),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> dispatchOrder(
    String orderId, {
    required String courierName,
    required String trackingNumber,
    DateTime? dispatchDate,
    DateTime? estimatedDelivery,
  }) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$_baseUrl/orders/$orderId/dispatch'),
            headers: _headers,
            body: jsonEncode({
              'courierName': courierName,
              'trackingNumber': trackingNumber,
              'dispatchDate': (dispatchDate ?? DateTime.now()).toIso8601String(),
              'estimatedDelivery': (estimatedDelivery ?? DateTime.now().add(const Duration(days: 7))).toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> confirmDelivery(
    String orderId, {
    bool inspectionPassed = true,
    String? receivedBy,
    String? notes,
  }) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$_baseUrl/orders/$orderId/confirm-delivery'),
            headers: _headers,
            body: jsonEncode({
              'inspectionPassed': inspectionPassed,
              if (receivedBy != null) 'receivedBy': receivedBy,
              if (notes != null) 'notes': notes,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 5. Dashboard, Suppliers, Notifications & Events
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>?> fetchBanners() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/banners'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => e as Map<String, dynamic>).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> fetchBuyerDashboard() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/dashboard/buyer'), headers: _headers)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        return body['data'] as Map<String, dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> fetchVendorDashboard() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/dashboard/vendor'), headers: _headers)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        return body['data'] as Map<String, dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  Future<List<VerifiedSupplier>?> fetchSuppliers() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/suppliers/featured'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => VerifiedSupplier.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<MedicalEvent>?> fetchUpcomingEvents() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/events/upcoming'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => MedicalEvent.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  IconData _iconForNotificationType(String? type) {
    switch (type?.toLowerCase()) {
      case 'order':
        return Icons.local_shipping_outlined;
      case 'quotation':
        return Icons.request_quote_outlined;
      case 'requirement':
        return Icons.assignment_turned_in_outlined;
      case 'chat':
        return Icons.chat_bubble_outline_rounded;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _colorForNotificationType(String? type) {
    switch (type?.toLowerCase()) {
      case 'order':
        return const Color(0xFF10B981);
      case 'quotation':
        return const Color(0xFF12B8B0);
      case 'requirement':
        return const Color(0xFF0C8A84);
      case 'chat':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFF0F766E);
    }
  }

  Future<List<AppNotification>?> fetchNotifications() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/notifications'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) {
            final m = e as Map<String, dynamic>;
            final typeStr = m['type']?.toString();
            return AppNotification(
              id: m['id']?.toString() ?? 'notif_${DateTime.now().microsecondsSinceEpoch}',
              title: m['title']?.toString() ?? 'Notification',
              message: m['body']?.toString() ?? (m['message']?.toString() ?? ''),
              timestamp: m['createdAt'] != null
                  ? DateTime.tryParse(m['createdAt'].toString()) ?? DateTime.now()
                  : DateTime.now(),
              icon: _iconForNotificationType(typeStr),
              color: _colorForNotificationType(typeStr),
              type: typeStr,
              referenceId: m['referenceId']?.toString(),
              isRead: m['isRead'] == true,
            );
          }).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchConversations() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/chats/conversations'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.cast<Map<String, dynamic>>();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<ChatMessage>?> fetchMessages(String conversationId, {String? currentUserId}) async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/chats/conversations/$conversationId/messages'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final body = _tryDecode(res.body);
        final list = body['data'] as List<dynamic>?;
        if (list != null) {
          return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>, currentUserId: currentUserId)).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<ChatMessage?> sendMessage({
    String? conversationId,
    String? recipientId,
    required String content,
    String? attachmentUrl,
  }) async {
    try {
      final payload = <String, dynamic>{
        'content': content,
        if (conversationId != null && conversationId.isNotEmpty) 'conversationId': conversationId,
        if (recipientId != null && recipientId.isNotEmpty) 'recipientId': recipientId,
        if (attachmentUrl != null && attachmentUrl.isNotEmpty) 'attachmentUrl': attachmentUrl,
      };

      final res = await http
          .post(
            Uri.parse('$_baseUrl/chats/messages'),
            headers: _headers,
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = _tryDecode(res.body);
        if (body['data'] != null) {
          return ChatMessage.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> markNotificationRead(String id) async {
    try {
      final res = await http
          .patch(Uri.parse('$_baseUrl/notifications/$id/read'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markAllNotificationsRead() async {
    try {
      final res = await http
          .patch(Uri.parse('$_baseUrl/notifications/read-all'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 6. Push Notifications (FCM)
  // ─────────────────────────────────────────────────────────────────────────
  Future<bool> registerFcmToken(String fcmToken, {String? userId}) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/users/fcm-token'),
            headers: _headers,
            body: jsonEncode({
              'fcmToken': fcmToken,
              if (userId != null && userId.isNotEmpty) 'userId': userId,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteFcmToken() async {
    try {
      final res = await http
          .delete(Uri.parse('$_baseUrl/users/fcm-token'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> sendTestPushNotification({String? title, String? body}) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/notifications/test-push'),
            headers: _headers,
            body: jsonEncode({
              if (title != null) 'title': title,
              if (body != null) 'body': body,
            }),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        return _tryDecode(res.body);
      }
    } catch (_) {}
    return null;
  }
}
