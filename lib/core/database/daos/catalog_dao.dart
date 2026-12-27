import 'package:drift/drift.dart';

import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/tables/tables.dart';

part 'catalog_dao.g.dart';

/// Data access object for categories, brands, products, banners, and favorites.
@DriftAccessor(
  tables: [
    Categories,
    Brands,
    Products,
    ProductVariants,
    Banners,
    Favorites,
    AppSettings,
  ],
)
class CatalogDao extends DatabaseAccessor<AppDatabase> with _$CatalogDaoMixin {
  CatalogDao(super.db);

  /// Normalizes product names so local `"Remas Land ..."` seed names match
  /// live Supabase product names during cart/favorites/reorder remapping.
  static String normalizeProductName(String name) =>
      name.trim().toLowerCase().replaceFirst(RegExp(r'^remas\s+land\s+'), '');

  static const CustomExpression<bool> _noActiveRemoteCategories =
      CustomExpression<bool>(
    "NOT EXISTS (SELECT 1 FROM categories c2 WHERE c2.id LIKE 'sb_%' AND c2.is_active = 1)",
  );

  static const CustomExpression<bool> _noActiveRemoteBrands =
      CustomExpression<bool>(
    "NOT EXISTS (SELECT 1 FROM brands b2 WHERE b2.id LIKE 'sb_%' AND b2.is_active = 1)",
  );

  static const CustomExpression<bool> _noActiveRemoteProducts =
      CustomExpression<bool>(
    "NOT EXISTS (SELECT 1 FROM products p2 WHERE p2.id LIKE 'sb_%' AND p2.is_active = 1)",
  );

  static const CustomExpression<bool> _noActiveRemoteBanners =
      CustomExpression<bool>(
    "NOT EXISTS (SELECT 1 FROM banners bn2 WHERE bn2.id LIKE 'sb_%' AND bn2.is_active = 1)",
  );

  Expression<bool> _visibleCategoriesFilter($CategoriesTable t) {
    return t.isActive.equals(true) &
        (t.id.like('sb_%') | _noActiveRemoteCategories);
  }

  Expression<bool> _visibleBrandsFilter($BrandsTable t) {
    return t.isActive.equals(true) &
        (t.id.like('sb_%') | _noActiveRemoteBrands);
  }

  Expression<bool> _visibleProductsFilter($ProductsTable t) {
    return t.isActive.equals(true) &
        (t.id.like('sb_%') | _noActiveRemoteProducts);
  }

  Expression<bool> _visibleBannersFilter($BannersTable t) {
    return t.isActive.equals(true) &
        (t.id.like('sb_%') | _noActiveRemoteBanners);
  }

  Stream<List<Category>> watchCategories() {
    return (select(categories)
          ..where(_visibleCategoriesFilter)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<Category?> getCategoryById(String id) {
    return (select(categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<Brand>> watchBrands() {
    return (select(brands)
          ..where(_visibleBrandsFilter)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Stream<List<Banner>> watchBanners() {
    return (select(banners)
          ..where(_visibleBannersFilter)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<List<ProductVariant>> getVariantsForProduct(String productId) {
    return (select(productVariants)
          ..where(
            (t) => t.productId.equals(productId) & t.isActive.equals(true),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.isDefault),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.pricePiasters),
          ]))
        .get();
  }

  Stream<String?> watchSettingValue(String key) {
    return (select(appSettings)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.valueJson);
  }

  Future<String?> getSettingValue(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.valueJson;
  }

  Stream<List<Product>> watchAllProducts() {
    return (select(products)..where(_visibleProductsFilter)).watch();
  }

  Future<Product?> getProductById(String id) {
    return (select(products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<Product>> watchProductsByCategory(String categoryId) {
    if (categoryId == 'all') {
      return watchAllProducts();
    }
    if (categoryId == 'offers') {
      return (select(products)
            ..where(
              (t) =>
                  _visibleProductsFilter(t) &
                  (t.isSpecialOffer.equals(true) |
                      t.originalPricePiasters.isNotNull()),
            ))
          .watch();
    }
    final query = select(products).join([
      innerJoin(categories, categories.id.equalsExp(products.categoryId)),
    ])
      ..where(
        _visibleProductsFilter(products) &
            (categories.id.equals(categoryId) |
                categories.slug.equals(categoryId)),
      );
    return query.watch().map(
          (rows) => rows.map((row) => row.readTable(products)).toList(),
        );
  }

  Stream<List<Product>> watchProductsByBrand(String brandId) {
    return (select(products)
          ..where((t) => _visibleProductsFilter(t) & t.brandId.equals(brandId)))
        .watch();
  }

  Stream<List<Product>> watchSpotlightProducts() {
    return (select(products)
          ..where(
            (t) => _visibleProductsFilter(t) & t.isSpotlight.equals(true),
          ))
        .watch();
  }

  Stream<List<Product>> watchSpecialOffers() {
    return (select(products)
          ..where(
            (t) => _visibleProductsFilter(t) & t.isSpecialOffer.equals(true),
          ))
        .watch();
  }

  Stream<List<Product>> watchPairingSuggestions() {
    return (select(products)
          ..where(
            (t) =>
                _visibleProductsFilter(t) & t.isPairingSuggestion.equals(true),
          ))
        .watch();
  }

  Future<List<Product>> searchProducts({
    required String query,
    bool onSaleOnly = false,
    String? categoryId,
  }) {
    final trimmed = query.trim().toLowerCase();
    final stmt = select(products);

    stmt.where((t) {
      Expression<bool> condition = _visibleProductsFilter(t);
      if (categoryId != null && categoryId != 'all') {
        condition = condition & t.categoryId.equals(categoryId);
      }
      if (onSaleOnly) {
        condition = condition & t.originalPricePiasters.isNotNull();
      }
      if (trimmed.isNotEmpty) {
        final pattern = '%$trimmed%';
        condition = condition &
            (t.name.lower().like(pattern) |
                t.nameAr.lower().like(pattern) |
                t.subtitle.lower().like(pattern) |
                t.subtitleAr.lower().like(pattern) |
                t.descriptionAr.lower().like(pattern) |
                t.farmLabel.lower().like(pattern) |
                t.farmLabelAr.lower().like(pattern));
      }
      return condition;
    });

    return stmt.get();
  }

  Stream<Set<String>> watchFavoriteIds() {
    return select(favorites)
        .watch()
        .map((rows) => rows.map((row) => row.productId).toSet());
  }

  Stream<List<Product>> watchFavoriteProducts() {
    final query = select(products).join([
      innerJoin(favorites, favorites.productId.equalsExp(products.id)),
    ])
      ..where(products.isActive.equals(true));
    return query.watch().map(
          (rows) => rows.map((row) => row.readTable(products)).toList(),
        );
  }

  /// Resolves a legacy `prod_*` ID (e.g. from historical orders) to its active
  /// synced `sb_*` product ID by matching product name when available.
  Future<String> resolveProductIdForCart(
    String productId, {
    String? fallbackName,
  }) async {
    final existing = await getProductById(productId);
    if (existing != null &&
        existing.id.startsWith('sb_') &&
        existing.isActive) {
      return existing.id;
    }

    final lookupName =
        (existing?.name ?? fallbackName ?? '').trim().toLowerCase();
    final normalizedLookup = normalizeProductName(lookupName);
    if (lookupName.isNotEmpty) {
      final activeRemote = await (select(products)
            ..where((t) => t.id.like('sb_%') & t.isActive.equals(true)))
          .get();
      for (final remote in activeRemote) {
        if (remote.name.trim().toLowerCase() == lookupName ||
            normalizeProductName(remote.name) == normalizedLookup) {
          return remote.id;
        }
      }
    }

    return existing?.id ?? productId;
  }

  Future<bool> toggleFavorite(String productId) async {
    final existing = await (select(favorites)
          ..where((t) => t.productId.equals(productId)))
        .getSingleOrNull();
    if (existing != null) {
      await (delete(favorites)..where((t) => t.productId.equals(productId)))
          .go();
      return false;
    }
    await into(favorites).insert(
      FavoritesCompanion.insert(productId: productId),
    );
    return true;
  }
}
