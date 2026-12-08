part of 'category_products_bloc.dart';

sealed class CategoryProductsEvent extends Equatable {
  const CategoryProductsEvent();

  @override
  List<Object?> get props => [];
}

final class CategoryProductsStarted extends CategoryProductsEvent {
  const CategoryProductsStarted(this.slug);

  final String slug;

  @override
  List<Object?> get props => [slug];
}

final class CategoryProductsSearchChanged extends CategoryProductsEvent {
  const CategoryProductsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class CategoryProductsFilterChanged extends CategoryProductsEvent {
  const CategoryProductsFilterChanged(this.filter);

  final String filter;

  @override
  List<Object?> get props => [filter];
}

final class CategoryProductsFiltersCleared extends CategoryProductsEvent {
  const CategoryProductsFiltersCleared();
}
