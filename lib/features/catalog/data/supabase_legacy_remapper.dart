import 'package:drift/drift.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/daos/catalog_dao.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// Remaps legacy seeded `prod_*` references in `cart_items` and `favorites`
/// onto their matching active `sb_*` product IDs without deleting user rows.
Future<void> remapLegacyCartAndFavorites({
  required AppDatabase db,
  required List<ProductEntity> activeRemote,
  required String idPrefix,
}) async {
  final sbByExactName = <String, String>{
    for (final p in activeRemote) p.name.trim().toLowerCase(): p.id,
  };
  final sbByNormalizedName = <String, String>{
    for (final p in activeRemote)
      CatalogDao.normalizeProductName(p.name): p.id,
  };

  final legacyProducts = await (db.select(db.products)
        ..where((t) => t.id.like('$idPrefix%').not()))
      .get();

  final legacyToSb = <String, String>{};
  for (final legacy in legacyProducts) {
    final exact = legacy.name.trim().toLowerCase();
    final targetSbId = sbByExactName[exact] ??
        sbByNormalizedName[CatalogDao.normalizeProductName(legacy.name)];
    if (targetSbId != null) {
      legacyToSb[legacy.id] = targetSbId;
    }
  }
  if (legacyToSb.isEmpty) return;

  final existingCart = await db.select(db.cartItems).get();
  final cartById = {for (final item in existingCart) item.productId: item};

  for (final entry in legacyToSb.entries) {
    final oldItem = cartById[entry.key];
    if (oldItem == null) continue;
    final targetId = entry.value;
    final existingTarget = cartById[targetId];
    if (existingTarget == null) {
      await (db.update(db.cartItems)
            ..where((t) => t.productId.equals(entry.key)))
          .write(CartItemsCompanion(productId: Value(targetId)));
      cartById.remove(entry.key);
      cartById[targetId] = oldItem.copyWith(productId: targetId);
    } else {
      final mergedQty = existingTarget.quantity + oldItem.quantity;
      await (db.update(db.cartItems)
            ..where((t) => t.productId.equals(targetId)))
          .write(CartItemsCompanion(quantity: Value(mergedQty)));
      await (db.delete(db.cartItems)
            ..where((t) => t.productId.equals(entry.key)))
          .go();
      cartById.remove(entry.key);
      cartById[targetId] = existingTarget.copyWith(quantity: mergedQty);
    }
  }

  final existingFavs = await db.select(db.favorites).get();
  final favIds = existingFavs.map((f) => f.productId).toSet();

  for (final entry in legacyToSb.entries) {
    if (!favIds.contains(entry.key)) continue;
    final targetId = entry.value;
    if (!favIds.contains(targetId)) {
      await (db.update(db.favorites)
            ..where((t) => t.productId.equals(entry.key)))
          .write(FavoritesCompanion(productId: Value(targetId)));
      favIds.remove(entry.key);
      favIds.add(targetId);
    } else {
      await (db.delete(db.favorites)
            ..where((t) => t.productId.equals(entry.key)))
          .go();
      favIds.remove(entry.key);
    }
  }
}
