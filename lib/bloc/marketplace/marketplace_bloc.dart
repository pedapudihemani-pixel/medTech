import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product.dart';
import 'marketplace_event.dart';
import 'marketplace_state.dart';

class MarketplaceBloc extends Bloc<MarketplaceEvent, MarketplaceState> {
  MarketplaceBloc()
      : super(const MarketplaceState(
          allProducts: [],
          categories: [],
        )) {
    on<LoadCatalogEvent>((event, emit) {
      // Dynamic catalog is populated via SetCatalogDataEvent from backend
    });

    on<FilterByCategoryEvent>((event, emit) {
      emit(state.copyWith(
        selectedCategoryId: event.categoryId,
        clearCategory: event.categoryId == null,
      ));
    });

    on<SearchProductsEvent>((event, emit) {
      emit(state.copyWith(searchQuery: event.query));
    });

    on<ToggleLowStockFilterEvent>((event, emit) {
      emit(state.copyWith(filterLowStockOnly: !state.filterLowStockOnly));
    });

    on<SortCatalogEvent>((event, emit) {
      emit(state.copyWith(sortBy: event.sortBy));
    });

    on<AddProductToCatalogEvent>((event, emit) {
      final updated = List<MedicalProduct>.from(state.allProducts)..insert(0, event.product);
      emit(state.copyWith(allProducts: updated));
    });

    on<UpdateProductStockEvent>((event, emit) {
      final updated = state.allProducts.map((p) {
        if (p.id == event.productId) {
          return p.copyWith(stockQuantity: event.newStock);
        }
        return p;
      }).toList();
      emit(state.copyWith(allProducts: updated));
    });

    on<SetCatalogDataEvent>((event, emit) {
      emit(state.copyWith(
        allProducts: event.products,
        categories: event.categories,
      ));
    });
  }
}

