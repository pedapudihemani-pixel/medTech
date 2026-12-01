import '../utils/format.dart';
import 'product.dart';

enum RequirementStatus {
  submitted,
  vendorResponses,
  negotiation,
  finalized,
}

enum QuotationStatus {
  pending,
  accepted,
  rejected,
  negotiating,
}

class VendorQuotation {
  final String id;
  final String requirementId;
  final String vendorId;
  final String vendorName;
  final double vendorRating;
  final String vendorLocation;
  final double unitPrice;
  final int quantity;
  final double totalPrice;
  final int deliveryDays;
  final int warrantyMonths;
  final String paymentTerms;
  final String additionalNotes;
  final QuotationStatus status;
  final DateTime createdAt;

  const VendorQuotation({
    required this.id,
    required this.requirementId,
    required this.vendorId,
    required this.vendorName,
    required this.vendorRating,
    required this.vendorLocation,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
    required this.deliveryDays,
    required this.warrantyMonths,
    required this.paymentTerms,
    required this.additionalNotes,
    this.status = QuotationStatus.pending,
    required this.createdAt,
  });

  String get formattedTotalPrice => formatInr(totalPrice);
  String get formattedUnitPrice => formatInr(unitPrice);

  VendorQuotation copyWith({QuotationStatus? status}) {
    return VendorQuotation(
      id: id,
      requirementId: requirementId,
      vendorId: vendorId,
      vendorName: vendorName,
      vendorRating: vendorRating,
      vendorLocation: vendorLocation,
      unitPrice: unitPrice,
      quantity: quantity,
      totalPrice: totalPrice,
      deliveryDays: deliveryDays,
      warrantyMonths: warrantyMonths,
      paymentTerms: paymentTerms,
      additionalNotes: additionalNotes,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory VendorQuotation.fromJson(Map<String, dynamic> json) {
    QuotationStatus qStatus = QuotationStatus.pending;
    final s = json['status']?.toString().toLowerCase();
    if (s == 'accepted') qStatus = QuotationStatus.accepted;
    if (s == 'rejected') qStatus = QuotationStatus.rejected;
    if (s == 'negotiating') qStatus = QuotationStatus.negotiating;

    return VendorQuotation(
      id: json['id']?.toString() ?? '',
      requirementId: json['requirementId']?.toString() ?? '',
      vendorId: json['vendorId']?.toString() ?? '',
      vendorName: json['vendorName']?.toString() ?? '',
      vendorRating: (json['vendorRating'] as num?)?.toDouble() ?? 4.8,
      vendorLocation: json['vendorLocation']?.toString() ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] is int
          ? json['quantity'] as int
          : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      deliveryDays: json['deliveryDays'] is int
          ? json['deliveryDays'] as int
          : int.tryParse(json['deliveryDays']?.toString() ?? '7') ?? 7,
      warrantyMonths: json['warrantyMonths'] is int
          ? json['warrantyMonths'] as int
          : int.tryParse(json['warrantyMonths']?.toString() ?? '12') ?? 12,
      paymentTerms: json['paymentTerms']?.toString() ?? 'Standard Terms',
      additionalNotes: json['additionalNotes']?.toString() ?? '',
      status: qStatus,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'requirementId': requirementId,
        'vendorId': vendorId,
        'vendorName': vendorName,
        'vendorRating': vendorRating,
        'vendorLocation': vendorLocation,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'totalPrice': totalPrice,
        'deliveryDays': deliveryDays,
        'warrantyMonths': warrantyMonths,
        'paymentTerms': paymentTerms,
        'additionalNotes': additionalNotes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };
}

class ProcurementRequirement {
  final String id;
  final String buyerId;
  final String buyerName;
  final String hospitalName;
  final String location;
  final String productName;
  final String categoryId;
  final int quantity;
  final String unit;
  final double? targetPrice;
  final DateTime neededByDate;
  final String deliveryLocation;
  final String specifications;
  final String? attachmentName;
  final RequirementStatus status;
  final List<VendorQuotation> quotations;
  final DateTime createdAt;

  const ProcurementRequirement({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.hospitalName,
    required this.location,
    required this.productName,
    required this.categoryId,
    required this.quantity,
    required this.unit,
    this.targetPrice,
    required this.neededByDate,
    required this.deliveryLocation,
    required this.specifications,
    this.attachmentName,
    this.status = RequirementStatus.submitted,
    this.quotations = const [],
    required this.createdAt,
  });

  String get statusDisplay {
    switch (status) {
      case RequirementStatus.submitted:
        return 'Submitted';
      case RequirementStatus.vendorResponses:
        return 'Vendor Responses';
      case RequirementStatus.negotiation:
        return 'Negotiation';
      case RequirementStatus.finalized:
        return 'Finalized';
    }
  }

  ProcurementRequirement copyWith({
    RequirementStatus? status,
    List<VendorQuotation>? quotations,
  }) {
    return ProcurementRequirement(
      id: id,
      buyerId: buyerId,
      buyerName: buyerName,
      hospitalName: hospitalName,
      location: location,
      productName: productName,
      categoryId: categoryId,
      quantity: quantity,
      unit: unit,
      targetPrice: targetPrice,
      neededByDate: neededByDate,
      deliveryLocation: deliveryLocation,
      specifications: specifications,
      attachmentName: attachmentName,
      status: status ?? this.status,
      quotations: quotations ?? this.quotations,
      createdAt: createdAt,
    );
  }

  factory ProcurementRequirement.fromJson(Map<String, dynamic> json) {
    RequirementStatus rStatus = RequirementStatus.submitted;
    final s = json['status']?.toString().toLowerCase();
    if (s == 'vendorresponses' || s == 'quoted' || s == 'vendor_responses') {
      rStatus = RequirementStatus.vendorResponses;
    } else if (s == 'negotiation') {
      rStatus = RequirementStatus.negotiation;
    } else if (s == 'finalized' || s == 'closed') {
      rStatus = RequirementStatus.finalized;
    }

    final parsedQuotes = (json['quotations'] as List<dynamic>?)
            ?.map((e) => VendorQuotation.fromJson(e as Map<String, dynamic>))
            .toList() ??
        <VendorQuotation>[];
    if (parsedQuotes.isEmpty && json['myQuotation'] is Map<String, dynamic>) {
      final mq = Map<String, dynamic>.from(json['myQuotation'] as Map);
      mq.putIfAbsent('requirementId', () => json['id']?.toString() ?? '');
      parsedQuotes.add(VendorQuotation.fromJson(mq));
    }

    return ProcurementRequirement(
      id: json['id']?.toString() ?? '',
      buyerId: json['buyerId']?.toString() ?? '',
      buyerName: json['buyerName']?.toString() ?? (json['hospitalName']?.toString() ?? ''),
      hospitalName: json['hospitalName']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      productName: json['productName']?.toString() ?? (json['title']?.toString() ?? ''),
      categoryId: json['categoryId']?.toString() ?? '',
      quantity: json['quantity'] is int
          ? json['quantity'] as int
          : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      unit: json['unit']?.toString() ?? 'Units',
      targetPrice: (json['targetPrice'] as num?)?.toDouble() ??
          (json['targetBudget'] as num?)?.toDouble(),
      neededByDate: json['neededByDate'] != null
          ? DateTime.tryParse(json['neededByDate'].toString()) ?? DateTime.now().add(const Duration(days: 14))
          : (json['deliveryTargetDate'] != null
              ? DateTime.tryParse(json['deliveryTargetDate'].toString()) ?? DateTime.now().add(const Duration(days: 14))
              : DateTime.now().add(const Duration(days: 14))),
      deliveryLocation: json['deliveryLocation']?.toString() ?? (json['location']?.toString() ?? ''),
      specifications: json['specifications']?.toString() ?? '',
      attachmentName: json['attachmentName']?.toString() ?? json['attachmentUrl']?.toString(),
      status: rStatus,
      quotations: parsedQuotes,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'buyerId': buyerId,
        'buyerName': buyerName,
        'hospitalName': hospitalName,
        'location': location,
        'productName': productName,
        'categoryId': categoryId,
        'quantity': quantity,
        'unit': unit,
        'targetPrice': targetPrice,
        'neededByDate': neededByDate.toIso8601String(),
        'deliveryLocation': deliveryLocation,
        'specifications': specifications,
        if (attachmentName != null) 'attachmentName': attachmentName,
        'status': status.name,
        'quotations': quotations.map((q) => q.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };
}

class ChatMessage {
  final String id;
  final String? conversationId;
  final String senderName;
  final String senderRole;
  final String message;
  final DateTime timestamp;
  final bool isMe;
  final MedicalProduct? attachedProduct;
  final VendorQuotation? attachedQuote;
  final String? attachedDocument;

  const ChatMessage({
    required this.id,
    this.conversationId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    required this.timestamp,
    required this.isMe,
    this.attachedProduct,
    this.attachedQuote,
    this.attachedDocument,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    final senderId = json['senderId']?.toString();
    final isMe = json['isMe'] == true || (currentUserId != null && senderId == currentUserId);
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString(),
      senderName: json['senderName']?.toString() ?? '',
      senderRole: json['senderRole']?.toString() ?? '',
      message: json['content']?.toString() ?? (json['message']?.toString() ?? ''),
      timestamp: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : (json['timestamp'] != null
              ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
              : DateTime.now()),
      isMe: isMe,
      attachedDocument: json['attachmentUrl']?.toString() ?? json['attachedDocument']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (conversationId != null) 'conversationId': conversationId,
        'senderName': senderName,
        'senderRole': senderRole,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'isMe': isMe,
        if (attachedDocument != null) 'attachedDocument': attachedDocument,
      };
}

