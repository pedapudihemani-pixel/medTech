import 'package:equatable/equatable.dart';
import '../../models/category.dart';
import '../../models/product.dart';

abstract class MarketplaceEvent extends Equatable {
  const MarketplaceEvent();

  @override
  List<Object?> get props => [];
}

class LoadCatalogEvent extends MarketplaceEvent {}

class FilterByCategoryEvent extends MarketplaceEvent {
  final String? categoryId;
  const FilterByCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class SearchProductsEvent extends MarketplaceEvent {
  final String query;
  const SearchProductsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ToggleLowStockFilterEvent extends MarketplaceEvent {}

class SortCatalogEvent extends MarketplaceEvent {
  final String sortBy;
  const SortCatalogEvent(this.sortBy);

  @override
  List<Object?> get props => [sortBy];
}

class AddProductToCatalogEvent extends MarketplaceEvent {
  final MedicalProduct product;
  const AddProductToCatalogEvent(this.product);

  @override
  List<Object?> get props => [product];
}

class UpdateProductStockEvent extends MarketplaceEvent {
  final String productId;
  final int newStock;
  const UpdateProductStockEvent(this.productId, this.newStock);

  @override
  List<Object?> get props => [productId, newStock];
}

class SetCatalogDataEvent extends MarketplaceEvent {
  final List<MedicalProduct> products;
  final List<ProductCategory> categories;
  const SetCatalogDataEvent(this.products, this.categories);

  @override
  List<Object?> get props => [products, categories];
}

