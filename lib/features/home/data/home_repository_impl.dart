import 'dart:async';

import 'package:remas_land/core/database/app_database.dart' as db;
import 'package:remas_land/core/database/daos/catalog_dao.dart';
import 'package:remas_land/features/catalog/data/catalog_mapper.dart';
import 'package:remas_land/features/home/domain/banner_entity.dart';
import 'package:remas_land/features/home/domain/home_feed_entity.dart';
import 'package:remas_land/features/home/domain/home_repository.dart';

/// Drift-backed implementation of [HomeRepository].
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._catalogDao);

  final CatalogDao _catalogDao;

  @override
  Stream<HomeFeedEntity> watchHomeFeed() {
    return Stream<HomeFeedEntity>.multi((controller) {
      List<db.Category>? categories;
      List<db.Brand>? brands;
      List<db.Banner>? banners;
      List<db.Product>? products;

      void emitIfReady() {
        if (categories == null ||
            brands == null ||
            banners == null ||
            products == null) {
          return;
        }
        final categoryEntities =
            categories!.map(CatalogMapper.categoryToEntity).toList();
        final now = DateTime.now();
        final bannerEntities = banners!
            .map(_bannerToEntity)
            .where((b) => b.isWithinWindow(now))
            .toList();
        final productEntities =
            products!.map(CatalogMapper.productToEntity).toList();
        final brandEntities =
            brands!.map(CatalogMapper.brandToEntity).toList();

        controller.add(
          HomeFeedEntity(
            heroBanners:
                bannerEntities.where((b) => b.bannerType == 'hero').toList(),
            coverBanners:
                bannerEntities.where((b) => b.bannerType == 'cover').toList(),
            dealBanners:
                bannerEntities.where((b) => b.bannerType == 'deal').toList(),
            offerCardBanners: bannerEntities
                .where((b) => b.bannerType == 'offer_card')
                .toList(),
            exploreCategories:
                categoryEntities.where((c) => c.isExploreFeatured).toList(),
            allCategories: categoryEntities,
            spotlightProducts:
                productEntities.where((p) => p.isSpotlight).toList(),
            specialOffers:
                productEntities.where((p) => p.isSpecialOffer).toList(),
            brands: brandEntities,
          ),
        );
      }

      final subs = [
        _catalogDao.watchCategories().listen(
          (data) {
            categories = data;
            emitIfReady();
          },
          onError: controller.addError,
        ),
        _catalogDao.watchBrands().listen(
          (data) {
            brands = data;
            emitIfReady();
          },
          onError: controller.addError,
        ),
        _catalogDao.watchBanners().listen(
          (data) {
            banners = data;
            emitIfReady();
          },
          onError: controller.addError,
        ),
        _catalogDao.watchAllProducts().listen(
          (data) {
            products = data;
            emitIfReady();
          },
          onError: controller.addError,
        ),
      ];

      controller.onCancel = () => Future.wait(
            subs.map((sub) => sub.cancel()),
          );
    });
  }

  static BannerEntity _bannerToEntity(db.Banner row) {
    return BannerEntity(
      id: row.id,
      badgeText: row.badgeText,
      badgeTextAr: row.badgeTextAr,
      title: row.title,
      titleAr: row.titleAr,
      subtitle: row.subtitle,
      subtitleAr: row.subtitleAr,
      ctaLabel: row.ctaLabel,
      ctaLabelAr: row.ctaLabelAr,
      targetCategoryId: row.targetCategoryId,
      productId: row.productId,
      imageAsset: row.imageAsset,
      backgroundImageAsset: row.backgroundImageAsset,
      priceText: row.priceText,
      priceTextAr: row.priceTextAr,
      gradientStartHex: row.gradientStartHex,
      gradientEndHex: row.gradientEndHex,
      ctaTextColorHex: row.ctaTextColorHex,
      discountColorHex: row.discountColorHex,
      rating: row.rating,
      bannerType: row.bannerType,
      sortOrder: row.sortOrder,
      startsAt: row.startsAt,
      endsAt: row.endsAt,
    );
  }
}
