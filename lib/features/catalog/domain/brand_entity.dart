import 'package:freezed_annotation/freezed_annotation.dart';

part 'brand_entity.freezed.dart';

/// Pure domain entity representing a partner dairy or pastry brand.
@freezed
abstract class BrandEntity with _$BrandEntity {
  const factory BrandEntity({
    required String id,
    required String name,
    @Default('') String nameAr,
    required String subtitle,
    @Default('') String subtitleAr,
    required int bgColorHex,
    required int textColorHex,
    required int sortOrder,
  }) = _BrandEntity;

  const BrandEntity._();

  String localizedName(bool isArabic) =>
      isArabic && nameAr.isNotEmpty ? nameAr : name;

  String localizedSubtitle(bool isArabic) =>
      isArabic && subtitleAr.isNotEmpty ? subtitleAr : subtitle;
}
