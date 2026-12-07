import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

part 'category_products_event.dart';
part 'category_products_state.dart';

/// BLoC managing products for a specific category/brand slug with local filtering.
class CategoryProductsBloc
    extends Bloc<CategoryProductsEvent, CategoryProductsState> {
  CategoryProductsBloc(this._repository)
      : super(const CategoryProductsState()) {
    on<CategoryProductsStarted>(_onStarted);
    on<CategoryProductsSearchChanged>(_onSearchChanged);
    on<CategoryProductsFilterChanged>(_onFilterChanged);
    on<CategoryProductsFiltersCleared>(_onFiltersCleared);
  }

  final CatalogRepository _repository;

  Future<void> _onStarted(
    CategoryProductsStarted event,
    Emitter<CategoryProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CategoryProductsStatus.loading,
        slug: event.slug,
      ),
    );

    await emit.forEach<List<ProductEntity>>(
      _repository.watchProductsByCategory(event.slug),
      onData: (products) => state.copyWith(
        status: CategoryProductsStatus.loaded,
        allProducts: products,
        filteredProducts: _applyFilters(
          products,
          query: state.searchQuery,
          filter: state.selectedFilter,
        ),
      ),
      onError: (error, _) => state.copyWith(
        status: CategoryProductsStatus.error,
        errorMessage: error.toString(),
      ),
    );
  }

  void _onSearchChanged(
    CategoryProductsSearchChanged event,
    Emitter<CategoryProductsState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: event.query,
        filteredProducts: _applyFilters(
          state.allProducts,
          query: event.query,
          filter: state.selectedFilter,
        ),
      ),
    );
  }

  void _onFilterChanged(
    CategoryProductsFilterChanged event,
    Emitter<CategoryProductsState> emit,
  ) {
    emit(
      state.copyWith(
        selectedFilter: event.filter,
        filteredProducts: _applyFilters(
          state.allProducts,
          query: state.searchQuery,
          filter: event.filter,
        ),
      ),
    );
  }

  void _onFiltersCleared(
    CategoryProductsFiltersCleared event,
    Emitter<CategoryProductsState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        selectedFilter: 'All',
        filteredProducts: _applyFilters(
          state.allProducts,
          query: '',
          filter: 'All',
        ),
      ),
    );
  }

  List<ProductEntity> _applyFilters(
    List<ProductEntity> items, {
    required String query,
    required String filter,
  }) {
    final kw = query.trim().toLowerCase();
    return items.where((p) {
      if (kw.isNotEmpty &&
          !p.name.toLowerCase().contains(kw) &&
          !p.nameAr.toLowerCase().contains(kw) &&
          !p.subtitle.toLowerCase().contains(kw) &&
          !p.subtitleAr.toLowerCase().contains(kw)) {
        return false;
      }
      if (filter == 'On Sale' && !p.isOnSale) {
        return false;
      }
      if (filter == 'Popular' && !p.isPopular) {
        return false;
      }
      return true;
    }).toList();
  }
}
