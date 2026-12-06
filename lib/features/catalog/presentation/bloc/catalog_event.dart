part of 'catalog_bloc.dart';

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

final class CatalogStarted extends CatalogEvent {
  const CatalogStarted();
}

final class CatalogFavoriteToggled extends CatalogEvent {
  const CatalogFavoriteToggled(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class _CatalogCategoriesUpdated extends CatalogEvent {
  const _CatalogCategoriesUpdated(this.categories);

  final List<CategoryEntity> categories;

  @override
  List<Object?> get props => [categories];
}

final class _CatalogProductsUpdated extends CatalogEvent {
  const _CatalogProductsUpdated(this.products);

  final List<ProductEntity> products;

  @override
  List<Object?> get props => [products];
}

final class _CatalogFavoriteIdsUpdated extends CatalogEvent {
  const _CatalogFavoriteIdsUpdated(this.favoriteIds);

  final Set<String> favoriteIds;

  @override
  List<Object?> get props => [favoriteIds];
}

final class _CatalogFavoriteProductsUpdated extends CatalogEvent {
  const _CatalogFavoriteProductsUpdated(this.favoriteProducts);

  final List<ProductEntity> favoriteProducts;

  @override
  List<Object?> get props => [favoriteProducts];
}

final class _CatalogErrorOccurred extends CatalogEvent {
  const _CatalogErrorOccurred(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
