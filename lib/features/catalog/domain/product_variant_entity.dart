import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_variant_entity.freezed.dart';

/// Pure domain entity representing a purchasable product size/weight variant.
@freezed
abstract class ProductVariantEntity with _$ProductVariantEntity {
  const factory ProductVariantEntity({
    required String id,
    required String productId,
    required String label,
    @Default('') String labelAr,
    required int pricePiasters,
    int? oldPricePiasters,
    required int stock,
    required int sortOrder,
    required bool isDefault,
    required bool isActive,
  }) = _ProductVariantEntity;

  const ProductVariantEntity._();

  String localizedLabel(bool isArabic) =>
      isArabic && labelAr.isNotEmpty ? labelAr : label;
}
