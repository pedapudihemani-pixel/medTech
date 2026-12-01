import 'package:flutter/material.dart';

class ProductCategory {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int itemCount;
  final String? imageUrl;
  final List<String> subcategories;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.itemCount,
    this.imageUrl,
    this.subcategories = const [],
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: Icons.medical_services_outlined,
      color: const Color(0xFF1E40AF),
      itemCount: json['itemCount'] is int
          ? json['itemCount'] as int
          : int.tryParse(json['itemCount']?.toString() ?? '0') ?? 0,
      imageUrl: json['imageUrl']?.toString(),
      subcategories: (json['subcategories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'itemCount': itemCount,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'subcategories': subcategories,
    };
  }
}
