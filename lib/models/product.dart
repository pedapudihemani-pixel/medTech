class BulkTier {
  final int minQuantity;
  final double pricePerUnit;
  final double discountPercent;

  const BulkTier({
    required this.minQuantity,
    required this.pricePerUnit,
    required this.discountPercent,
  });

  factory BulkTier.fromJson(Map<String, dynamic> json) {
    return BulkTier(
      minQuantity: json['minQuantity'] is int
          ? json['minQuantity'] as int
          : int.tryParse(json['minQuantity']?.toString() ?? '1') ?? 1,
      pricePerUnit: (json['pricePerUnit'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'minQuantity': minQuantity,
        'pricePerUnit': pricePerUnit,
        'discountPercent': discountPercent,
      };
}

class MedicalProduct {
  final String id;
  final String sku;
  final String name;
  final String categoryId;
  final String categoryName;
  final String? subcategory;
  final String brand;
  final String description;
  final double price;
  final String unit;
  final int stockQuantity;
  final int minOrderQuantity;
  final double rating;
  final int reviewCount;
  final List<String> certifications;
  final Map<String, String> specifications;
  final String imageUrl;
  final bool isSterile;
  final int lowStockThreshold;
  final List<BulkTier> bulkTiers;
  final String? vendorId;
  final String vendor;
  final String location;
  final bool isQuoteOnly;

  const MedicalProduct({
    required this.id,
    required this.sku,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    this.subcategory,
    required this.brand,
    required this.description,
    required this.price,
    required this.unit,
    required this.stockQuantity,
    this.minOrderQuantity = 1,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.certifications,
    required this.specifications,
    required this.imageUrl,
    this.isSterile = true,
    this.lowStockThreshold = 50,
    this.bulkTiers = const [],
    this.vendorId,
    this.vendor = 'Authorized Medical Distributor',
    this.location = 'India',
    this.isQuoteOnly = false,
  });

  bool get isLowStock => stockQuantity <= lowStockThreshold;
  bool get isOutOfStock => stockQuantity <= 0;

  double getPriceForQuantity(int qty) {
    if (bulkTiers.isEmpty) return price;
    BulkTier? matchingTier;
    for (var tier in bulkTiers) {
      if (qty >= tier.minQuantity) {
        if (matchingTier == null || tier.minQuantity > matchingTier.minQuantity) {
          matchingTier = tier;
        }
      }
    }
    return matchingTier?.pricePerUnit ?? price;
  }

  MedicalProduct copyWith({
    String? id,
    String? sku,
    String? name,
    String? categoryId,
    String? categoryName,
    String? brand,
    String? description,
    double? price,
    String? unit,
    int? stockQuantity,
    int? minOrderQuantity,
    double? rating,
    int? reviewCount,
    List<String>? certifications,
    Map<String, String>? specifications,
    String? imageUrl,
    bool? isSterile,
    int? lowStockThreshold,
    List<BulkTier>? bulkTiers,
  }) {
    return MedicalProduct(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minOrderQuantity: minOrderQuantity ?? this.minOrderQuantity,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      certifications: certifications ?? this.certifications,
      specifications: specifications ?? this.specifications,
      imageUrl: imageUrl ?? this.imageUrl,
      isSterile: isSterile ?? this.isSterile,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      bulkTiers: bulkTiers ?? this.bulkTiers,
    );
  }

  factory MedicalProduct.fromJson(Map<String, dynamic> json) {
    return MedicalProduct(
      id: json['id']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      subcategory: json['subcategory']?.toString(),
      brand: json['brand']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit']?.toString() ?? 'Complete System',
      stockQuantity: json['stockQuantity'] is int
          ? json['stockQuantity'] as int
          : int.tryParse(json['stockQuantity']?.toString() ?? '0') ?? 0,
      minOrderQuantity: json['minOrderQuantity'] is int
          ? json['minOrderQuantity'] as int
          : int.tryParse(json['minOrderQuantity']?.toString() ?? '1') ?? 1,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: json['reviewCount'] is int
          ? json['reviewCount'] as int
          : int.tryParse(json['reviewCount']?.toString() ?? '0') ?? 0,
      certifications: (json['certifications'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      specifications: (json['specifications'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          const {},
      imageUrl: json['imageUrl']?.toString() ?? '',
      isSterile: json['isSterile'] == true,
      lowStockThreshold: json['lowStockThreshold'] is int
          ? json['lowStockThreshold'] as int
          : int.tryParse(json['lowStockThreshold']?.toString() ?? '50') ?? 50,
      bulkTiers: (json['bulkTiers'] as List<dynamic>?)
              ?.map((e) => BulkTier.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      vendorId: json['vendorId']?.toString(),
      vendor: json['vendor']?.toString() ?? 'Authorized Medical Distributor',
      location: json['location']?.toString() ?? 'India',
      isQuoteOnly: json['isQuoteOnly'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'name': name,
        'categoryId': categoryId,
        'categoryName': categoryName,
        if (subcategory != null && subcategory!.isNotEmpty) 'subcategory': subcategory,
        'brand': brand,
        'description': description,
        'price': price,
        'unit': unit,
        'stockQuantity': stockQuantity,
        'minOrderQuantity': minOrderQuantity,
        'rating': rating,
        'reviewCount': reviewCount,
        'certifications': certifications,
        'specifications': specifications,
        'imageUrl': imageUrl,
        'isSterile': isSterile,
        'lowStockThreshold': lowStockThreshold,
        'bulkTiers': bulkTiers.map((t) => t.toJson()).toList(),
        if (vendorId != null) 'vendorId': vendorId,
        'vendor': vendor,
        'location': location,
        'isQuoteOnly': isQuoteOnly,
      };
}

