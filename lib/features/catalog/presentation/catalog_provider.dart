import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remas_land/core/database/database_provider.dart';
import 'package:remas_land/core/supabase/supabase_provider.dart';
import 'package:remas_land/features/catalog/data/catalog_repository_impl.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// Override-friendly provider for [CatalogRepository].
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepositoryImpl(ref.watch(catalogDaoProvider));
});

/// Service that fetches active products from Supabase and syncs to local DB.
final supabaseProductsServiceProvider =
    Provider<SupabaseProductsService>((ref) {
  return SupabaseProductsService(
    client: ref.watch(supabaseClientProvider),
    db: ref.watch(appDatabaseProvider),
  );
});

/// Fetches live active products from Supabase and syncs them into local SQLite.
final supabaseProductsProvider = FutureProvider<List<ProductEntity>>((ref) {
  return ref.watch(supabaseProductsServiceProvider).syncProductsToLocalDb();
});

final categoriesProvider = StreamProvider<List<CategoryEntity>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchCategories();
});

final categoryProductsProvider =
    StreamProvider.family<List<ProductEntity>, String>((ref, categoryId) {
  return ref
      .watch(catalogRepositoryProvider)
      .watchProductsByCategory(categoryId);
});

final favoriteIdsProvider = StreamProvider<Set<String>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchFavoriteIds();
});

final favoriteProductsProvider = StreamProvider<List<ProductEntity>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchFavoriteProducts();
});

final allProductsProvider = StreamProvider<List<ProductEntity>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchProductsByCategory('all');
});

final productByIdProvider =
    FutureProvider.family<ProductEntity?, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).getProductById(id);
});
