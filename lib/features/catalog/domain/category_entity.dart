import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_entity.freezed.dart';

/// Pure domain entity representing a product category / aisle.
@freezed
abstract class CategoryEntity with _$CategoryEntity {
  const factory CategoryEntity({
    required String id,
    @Default('') String slug,
    required String name,
    @Default('') String nameAr,
    required String subtitle,
    @Default('') String subtitleAr,
    required String imageAsset,
    required String bannerTitle,
    @Default('') String bannerTitleAr,
    required String bannerSubtitle,
    @Default('') String bannerSubtitleAr,
    required String bannerBadge,
    @Default('') String bannerBadgeAr,
    required String bannerDiscountText,
    @Default('') String bannerDiscountTextAr,
    required int sortOrder,
    required bool isExploreFeatured,
    required bool isTrending,
  }) = _CategoryEntity;

  const CategoryEntity._();

  String localizedName(bool isArabic) =>
      isArabic && nameAr.isNotEmpty ? nameAr : name;

  String localizedSubtitle(bool isArabic) =>
      isArabic && subtitleAr.isNotEmpty ? subtitleAr : subtitle;

  String localizedBannerTitle(bool isArabic) =>
      isArabic && bannerTitleAr.isNotEmpty ? bannerTitleAr : bannerTitle;

  String localizedBannerSubtitle(bool isArabic) =>
      isArabic && bannerSubtitleAr.isNotEmpty
      ? bannerSubtitleAr
      : bannerSubtitle;

  String localizedBannerBadge(bool isArabic) =>
      isArabic && bannerBadgeAr.isNotEmpty ? bannerBadgeAr : bannerBadge;

  String localizedBannerDiscountText(bool isArabic) =>
      isArabic && bannerDiscountTextAr.isNotEmpty
      ? bannerDiscountTextAr
      : bannerDiscountText;
}
