import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

/// App-wide BLoC watching categories, catalog products, and favorites.
class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc(this._repository) : super(const CatalogState()) {
    on<CatalogStarted>(_onStarted);
    on<CatalogFavoriteToggled>(_onFavoriteToggled);
    on<_CatalogCategoriesUpdated>(_onCategoriesUpdated);
    on<_CatalogProductsUpdated>(_onProductsUpdated);
    on<_CatalogFavoriteIdsUpdated>(_onFavoriteIdsUpdated);
    on<_CatalogFavoriteProductsUpdated>(_onFavoriteProductsUpdated);
    on<_CatalogErrorOccurred>(_onErrorOccurred);
  }

  final CatalogRepository _repository;
  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  StreamSubscription<List<ProductEntity>>? _productsSub;
  StreamSubscription<Set<String>>? _favIdsSub;
  StreamSubscription<List<ProductEntity>>? _favProductsSub;

  Future<void> _onStarted(
    CatalogStarted event,
    Emitter<CatalogState> emit,
  ) async {
    emit(state.copyWith(status: CatalogStatus.loading));
    await _cancelSubscriptions();

    _categoriesSub = _repository.watchCategories().listen(
      (categories) => add(_CatalogCategoriesUpdated(categories)),
      onError: (Object error) => add(_CatalogErrorOccurred(error.toString())),
    );
    _productsSub = _repository.watchProductsByCategory('all').listen(
      (products) => add(_CatalogProductsUpdated(products)),
      onError: (Object error) => add(_CatalogErrorOccurred(error.toString())),
    );
    _favIdsSub = _repository.watchFavoriteIds().listen(
      (ids) => add(_CatalogFavoriteIdsUpdated(ids)),
      onError: (Object error) => add(_CatalogErrorOccurred(error.toString())),
    );
    _favProductsSub = _repository.watchFavoriteProducts().listen(
      (products) => add(_CatalogFavoriteProductsUpdated(products)),
      onError: (Object error) => add(_CatalogErrorOccurred(error.toString())),
    );
  }

  Future<void> _onFavoriteToggled(
    CatalogFavoriteToggled event,
    Emitter<CatalogState> emit,
  ) async {
    await _repository.toggleFavorite(event.productId);
  }

  void _onCategoriesUpdated(
    _CatalogCategoriesUpdated event,
    Emitter<CatalogState> emit,
  ) {
    emit(
      state.copyWith(
        status: CatalogStatus.loaded,
        categories: event.categories,
      ),
    );
  }

  void _onProductsUpdated(
    _CatalogProductsUpdated event,
    Emitter<CatalogState> emit,
  ) {
    emit(
      state.copyWith(
        status: CatalogStatus.loaded,
        allProducts: event.products,
      ),
    );
  }

  void _onFavoriteIdsUpdated(
    _CatalogFavoriteIdsUpdated event,
    Emitter<CatalogState> emit,
  ) {
    emit(state.copyWith(favoriteIds: event.favoriteIds));
  }

  void _onFavoriteProductsUpdated(
    _CatalogFavoriteProductsUpdated event,
    Emitter<CatalogState> emit,
  ) {
    emit(
      state.copyWith(
        status: CatalogStatus.loaded,
        favoriteProducts: event.favoriteProducts,
      ),
    );
  }

  void _onErrorOccurred(
    _CatalogErrorOccurred event,
    Emitter<CatalogState> emit,
  ) {
    emit(
      state.copyWith(
        status: CatalogStatus.error,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _cancelSubscriptions() async {
    await _categoriesSub?.cancel();
    await _productsSub?.cancel();
    await _favIdsSub?.cancel();
    await _favProductsSub?.cancel();
  }

  @override
  Future<void> close() async {
    await _cancelSubscriptions();
    return super.close();
  }
}
