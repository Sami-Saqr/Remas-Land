part of 'category_products_bloc.dart';

enum CategoryProductsStatus { initial, loading, loaded, error }

class CategoryProductsState extends Equatable {
  const CategoryProductsState({
    this.status = CategoryProductsStatus.initial,
    this.slug = 'all',
    this.allProducts = const [],
    this.filteredProducts = const [],
    this.searchQuery = '',
    this.selectedFilter = 'All',
    this.errorMessage,
  });

  final CategoryProductsStatus status;
  final String slug;
  final List<ProductEntity> allProducts;
  final List<ProductEntity> filteredProducts;
  final String searchQuery;
  final String selectedFilter;
  final String? errorMessage;

  CategoryProductsState copyWith({
    CategoryProductsStatus? status,
    String? slug,
    List<ProductEntity>? allProducts,
    List<ProductEntity>? filteredProducts,
    String? searchQuery,
    String? selectedFilter,
    String? errorMessage,
  }) {
    return CategoryProductsState(
      status: status ?? this.status,
      slug: slug ?? this.slug,
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        slug,
        allProducts,
        filteredProducts,
        searchQuery,
        selectedFilter,
        errorMessage,
      ];
}
