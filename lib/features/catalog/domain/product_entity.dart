import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_entity.freezed.dart';

/// Pure domain entity representing a store item (prices in integer piasters).
@freezed
abstract class ProductEntity with _$ProductEntity {
  const factory ProductEntity({
    required String id,
    required String name,
    @Default('') String nameAr,
    required String subtitle,
    @Default('') String subtitleAr,
    required String description,
    @Default('') String descriptionAr,
    required String categoryId,
    required String brandId,
    required String farmLabel,
    @Default('') String farmLabelAr,
    required String unitLabel,
    @Default('') String unitLabelAr,
    required int pricePiasters,
    int? originalPricePiasters,
    String? badgeText,
    String? badgeTextAr,
    @Default('primary') String badgeTone,
    required String imageAsset,
    required double rating,
    required int reviewCount,
    required int stockCount,
    required bool isSpotlight,
    required bool isSpecialOffer,
    required bool isNewArrival,
    required bool isPopular,
    required bool isPairingSuggestion,
  }) = _ProductEntity;

  const ProductEntity._();

  String localizedName(bool isArabic) =>
      isArabic && nameAr.isNotEmpty ? nameAr : name;

  String localizedSubtitle(bool isArabic) =>
      isArabic && subtitleAr.isNotEmpty ? subtitleAr : subtitle;

  String localizedDescription(bool isArabic) =>
      isArabic && descriptionAr.isNotEmpty ? descriptionAr : description;

  String localizedFarmLabel(bool isArabic) =>
      isArabic && farmLabelAr.isNotEmpty ? farmLabelAr : farmLabel;

  String localizedUnitLabel(bool isArabic) =>
      isArabic && unitLabelAr.isNotEmpty ? unitLabelAr : unitLabel;

  String? localizedBadgeText(bool isArabic) =>
      isArabic && badgeTextAr != null && badgeTextAr!.isNotEmpty
          ? badgeTextAr
          : badgeText;

  int get savingsPiasters => originalPricePiasters != null &&
          originalPricePiasters! > pricePiasters
      ? originalPricePiasters! - pricePiasters
      : 0;

  bool get isOnSale => savingsPiasters > 0;
}
