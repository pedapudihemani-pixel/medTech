import 'package:equatable/equatable.dart';
import '../../models/category.dart';
import '../../models/product.dart';

class MarketplaceState extends Equatable {
  final List<MedicalProduct> allProducts;
  final List<ProductCategory> categories;
  final String? selectedCategoryId;
  final String searchQuery;
  final bool filterLowStockOnly;
  final String sortBy;

  const MarketplaceState({
    required this.allProducts,
    required this.categories,
    this.selectedCategoryId,
    this.searchQuery = '',
    this.filterLowStockOnly = false,
    this.sortBy = 'popular',
  });

  List<MedicalProduct> get filteredProducts {
    var list = allProducts.where((p) {
      if (selectedCategoryId != null && p.categoryId != selectedCategoryId) {
        return false;
      }
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final matchName = p.name.toLowerCase().contains(query);
        final matchBrand = p.brand.toLowerCase().contains(query);
        final matchSku = p.sku.toLowerCase().contains(query);
        final matchDesc = p.description.toLowerCase().contains(query);
        if (!matchName && !matchBrand && !matchSku && !matchDesc) return false;
      }
      if (filterLowStockOnly && !p.isLowStock) {
        return false;
      }
      return true;
    }).toList();

    switch (sortBy) {
      case 'price_low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'stock':
        list.sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
        break;
      case 'popular':
      default:
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
    }

    return list;
  }

  MarketplaceState copyWith({
    List<MedicalProduct>? allProducts,
    List<ProductCategory>? categories,
    String? selectedCategoryId,
    bool clearCategory = false,
    String? searchQuery,
    bool? filterLowStockOnly,
    String? sortBy,
  }) {
    return MarketplaceState(
      allProducts: allProducts ?? this.allProducts,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      filterLowStockOnly: filterLowStockOnly ?? this.filterLowStockOnly,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  List<Object?> get props => [
        allProducts,
        categories,
        selectedCategoryId,
        searchQuery,
        filterLowStockOnly,
        sortBy,
      ];
}

