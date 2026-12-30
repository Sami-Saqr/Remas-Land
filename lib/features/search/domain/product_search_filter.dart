import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/search/presentation/widgets/search_filter_sheet.dart';

/// Pure, stateless filter and sort pipeline for search results.
///
/// Keeps filtering and sorting logic out of [SearchScreen] state so it can be
/// reused and unit-tested independently.
abstract final class ProductSearchFilter {
  /// Filters [products] by category and EGP price bounds (converted to integer
  /// piasters), then orders them according to [options.sortBy].
  static List<ProductEntity> apply({
    required List<ProductEntity> products,
    required SearchFilterOptions options,
    String? fallbackCategoryChip,
  }) {
    var filtered = List<ProductEntity>.from(products);
    final activeCategory =
        options.category ??
        (fallbackCategoryChip == null || fallbackCategoryChip == 'All'
            ? null
            : fallbackCategoryChip);

    if (activeCategory != null) {
      final needle = activeCategory.toLowerCase();
      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(needle) ||
            product.categoryId.toLowerCase().contains(needle) ||
            product.description.toLowerCase().contains(needle);
      }).toList();
    }

    if (options.minPriceEgp != null) {
      final minPiasters = (options.minPriceEgp! * AppConstants.piastersPerEgp)
          .round();
      filtered = filtered
          .where((product) => product.pricePiasters >= minPiasters)
          .toList();
    }

    if (options.maxPriceEgp != null) {
      final maxPiasters = (options.maxPriceEgp! * AppConstants.piastersPerEgp)
          .round();
      filtered = filtered
          .where((product) => product.pricePiasters <= maxPiasters)
          .toList();
    }

    return _sort(filtered, options.sortBy);
  }

  static List<ProductEntity> _sort(
    List<ProductEntity> products,
    SearchSortOption sortBy,
  ) {
    switch (sortBy) {
      case SearchSortOption.popular:
        products.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
        return products;
      case SearchSortOption.priceLowToHigh:
        products.sort((a, b) => a.pricePiasters.compareTo(b.pricePiasters));
        return products;
      case SearchSortOption.newest:
        return products.reversed.toList();
    }
  }
}
