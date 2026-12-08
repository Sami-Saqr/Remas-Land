part of 'catalog_bloc.dart';

enum CatalogStatus { initial, loading, loaded, error }

class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.categories = const [],
    this.allProducts = const [],
    this.favoriteIds = const {},
    this.favoriteProducts = const [],
    this.errorMessage,
  });

  final CatalogStatus status;
  final List<CategoryEntity> categories;
  final List<ProductEntity> allProducts;
  final Set<String> favoriteIds;
  final List<ProductEntity> favoriteProducts;
  final String? errorMessage;

  CatalogState copyWith({
    CatalogStatus? status,
    List<CategoryEntity>? categories,
    List<ProductEntity>? allProducts,
    Set<String>? favoriteIds,
    List<ProductEntity>? favoriteProducts,
    String? errorMessage,
  }) {
    return CatalogState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      allProducts: allProducts ?? this.allProducts,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favoriteProducts: favoriteProducts ?? this.favoriteProducts,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        categories,
        allProducts,
        favoriteIds,
        favoriteProducts,
        errorMessage,
      ];
}
