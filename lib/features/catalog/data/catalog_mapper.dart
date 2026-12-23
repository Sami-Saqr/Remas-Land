import 'package:remas_land/core/database/app_database.dart' as db;
import 'package:remas_land/features/catalog/domain/brand_entity.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/domain/product_variant_entity.dart';

/// Maps Drift catalog rows to pure domain entities.
abstract final class CatalogMapper {
  static CategoryEntity categoryToEntity(db.Category row) {
    return CategoryEntity(
      id: row.id,
      slug: row.slug.isNotEmpty ? row.slug : row.id,
      name: row.name,
      nameAr: row.nameAr,
      subtitle: row.subtitle,
      subtitleAr: row.subtitleAr,
      imageAsset: row.imageAsset,
      bannerTitle: row.bannerTitle,
      bannerTitleAr: row.bannerTitleAr,
      bannerSubtitle: row.bannerSubtitle,
      bannerSubtitleAr: row.bannerSubtitleAr,
      bannerBadge: row.bannerBadge,
      bannerBadgeAr: row.bannerBadgeAr,
      bannerDiscountText: row.bannerDiscountText,
      bannerDiscountTextAr: row.bannerDiscountTextAr,
      sortOrder: row.sortOrder,
      isExploreFeatured: row.isExploreFeatured,
      isTrending: row.isTrending,
    );
  }

  static BrandEntity brandToEntity(db.Brand row) {
    return BrandEntity(
      id: row.id,
      name: row.name,
      nameAr: row.nameAr,
      subtitle: row.subtitle,
      subtitleAr: row.subtitleAr,
      bgColorHex: row.bgColorHex,
      textColorHex: row.textColorHex,
      sortOrder: row.sortOrder,
    );
  }

  static ProductEntity productToEntity(db.Product row) {
    return ProductEntity(
      id: row.id,
      name: row.name,
      nameAr: row.nameAr,
      subtitle: row.subtitle,
      subtitleAr: row.subtitleAr,
      description: row.description,
      descriptionAr: row.descriptionAr,
      categoryId: row.categoryId,
      brandId: row.brandId,
      farmLabel: row.farmLabel,
      farmLabelAr: row.farmLabelAr,
      unitLabel: row.unitLabel,
      unitLabelAr: row.unitLabelAr,
      pricePiasters: row.pricePiasters,
      originalPricePiasters: row.originalPricePiasters,
      badgeText: row.badgeText,
      badgeTextAr: row.badgeTextAr,
      badgeTone: row.badgeTone,
      imageAsset: row.imageAsset,
      rating: row.rating,
      reviewCount: row.reviewCount,
      stockCount: row.stockCount,
      isSpotlight: row.isSpotlight,
      isSpecialOffer: row.isSpecialOffer,
      isNewArrival: row.isNewArrival,
      isPopular: row.isPopular,
      isPairingSuggestion: row.isPairingSuggestion,
    );
  }

  static ProductVariantEntity variantToEntity(db.ProductVariant row) {
    return ProductVariantEntity(
      id: row.id,
      productId: row.productId,
      label: row.label,
      labelAr: row.labelAr,
      pricePiasters: row.pricePiasters,
      oldPricePiasters: row.oldPricePiasters,
      stock: row.stock,
      sortOrder: row.sortOrder,
      isDefault: row.isDefault,
      isActive: row.isActive,
    );
  }
}
