import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// A display size option with its exact proportional price multiplier relative
/// to the product's base [ProductEntity.pricePiasters].
typedef ProductSizeOption = ({String label, double multiplier});

/// Resolved size options plus the [defaultIndex] whose multiplier is `1.0`
/// (matching the product's base `unitLabel` and `pricePiasters`).
typedef ResolvedProductSizes = ({
  List<ProductSizeOption> options,
  int defaultIndex,
});

/// Computes logical, proportional size options for products that do not define
/// explicit database variants.
///
/// The option at [ResolvedProductSizes.defaultIndex] always has `multiplier == 1.0`,
/// guaranteeing that opening [ProductDetailScreen] displays the exact
/// `pricePiasters` defined in `seed_products_data.dart`.
ResolvedProductSizes resolveProductSizes(
  ProductEntity product, {
  required bool isArabic,
}) {
  final category = product.categoryId.toLowerCase();
  final unitText = '${product.unitLabel} ${product.unitLabelAr}'.toLowerCase();
  final fullText =
      '${product.name} ${product.nameAr} ${product.unitLabel} ${product.unitLabelAr}'
          .toLowerCase();

  final isLiquidDrink =
      category == 'milk' ||
      fullText.contains('rayeb') ||
      fullText.contains('رايب') ||
      fullText.contains('milk') ||
      fullText.contains('حليب') ||
      unitText.contains('ml') ||
      unitText.contains('مل') ||
      unitText.contains('1l') ||
      unitText.contains('2l') ||
      unitText.contains('لتر');

  if (isLiquidDrink) {
    if (unitText.contains('250') ||
        fullText.contains('mini') ||
        fullText.contains('ميني')) {
      return (
        options: [
          (label: isArabic ? '٢٥٠ مل' : '250 ml', multiplier: 1.0),
          (label: isArabic ? '٥٠٠ مل' : '500 ml', multiplier: 2.0),
          (label: isArabic ? '١ لتر' : '1L', multiplier: 4.0),
        ],
        defaultIndex: 0,
      );
    }
    if (unitText.contains('500')) {
      return (
        options: [
          (label: isArabic ? '٥٠٠ مل' : '500 ml', multiplier: 1.0),
          (label: isArabic ? '١ لتر' : '1L', multiplier: 2.0),
          (label: isArabic ? '٢ لتر' : '2L', multiplier: 4.0),
        ],
        defaultIndex: 0,
      );
    }
    // Base is 1L: 500 ml is half price, 1L is exact seed price, 2L is double.
    return (
      options: [
        (label: isArabic ? '٥٠٠ مل' : '500 ml', multiplier: 0.5),
        (label: isArabic ? '١ لتر' : '1L', multiplier: 1.0),
        (label: isArabic ? '٢ لتر' : '2L', multiplier: 2.0),
      ],
      defaultIndex: 1,
    );
  }

  if (category == 'yogurt') {
    return (
      options: [
        (label: isArabic ? 'عبوة واحدة' : '1 Pack', multiplier: 1.0),
        (label: isArabic ? 'عبوة ٤ أكواب' : '4-Pack', multiplier: 4.0),
        (label: isArabic ? 'عبوة ٦ أكواب' : '6-Pack', multiplier: 6.0),
      ],
      defaultIndex: 0,
    );
  }

  if (category == 'desserts' || category == 'ice-cream') {
    return (
      options: [
        (label: isArabic ? 'عبوة واحدة' : '1 Pack', multiplier: 1.0),
        (label: isArabic ? 'عبوتان' : '2-Pack', multiplier: 2.0),
        (label: isArabic ? '٤ عبوات' : '4-Pack', multiplier: 4.0),
      ],
      defaultIndex: 0,
    );
  }

  // Weight-based products (cheese, fresh-natural, salad, packaged spreads/rolls).
  if (unitText.contains('500')) {
    return (
      options: [
        (label: isArabic ? '٢٥٠ جم' : '250g', multiplier: 0.5),
        (label: isArabic ? '٥٠٠ جم' : '500g', multiplier: 1.0),
        (label: isArabic ? '١ كجم' : '1 kg', multiplier: 2.0),
      ],
      defaultIndex: 1,
    );
  }

  if (unitText.contains('250')) {
    return (
      options: [
        (label: isArabic ? '٢٥٠ جم' : '250g', multiplier: 1.0),
        (label: isArabic ? '٥٠٠ جم' : '500g', multiplier: 2.0),
        (label: isArabic ? '١ كجم' : '1 kg', multiplier: 4.0),
      ],
      defaultIndex: 0,
    );
  }

  if (unitText.contains('1 kg') || unitText.contains('١ كجم')) {
    return (
      options: [
        (label: isArabic ? '٢٥٠ جم' : '250g', multiplier: 0.25),
        (label: isArabic ? '٥٠٠ جم' : '500g', multiplier: 0.5),
        (label: isArabic ? '١ كجم' : '1 kg', multiplier: 1.0),
      ],
      defaultIndex: 2,
    );
  }

  // Fixed jar/roll weights (e.g. 240g, 300g, 350g, 400g) -> exact unit + packs.
  final baseLabel = product.localizedUnitLabel(isArabic);
  return (
    options: [
      (
        label: baseLabel.isNotEmpty
            ? baseLabel
            : (isArabic ? 'عبوة' : '1 Unit'),
        multiplier: 1.0,
      ),
      (label: isArabic ? 'عبوتان' : '2-Pack', multiplier: 2.0),
      (label: isArabic ? '٣ عبوات' : '3-Pack', multiplier: 3.0),
    ],
    defaultIndex: 0,
  );
}

/// Backward-compatible wrapper returning only the list of size options.
List<ProductSizeOption> resolveDefaultProductSizes(
  ProductEntity product, {
  required bool isArabic,
}) {
  return resolveProductSizes(product, isArabic: isArabic).options;
}

/// Calculates the total display price in integer piasters for a chosen unit
/// price and quantity.
int calculateDisplayedProductTotalPiasters({
  required int unitPricePiasters,
  required int quantity,
}) {
  final safeQty = quantity < 1 ? 1 : quantity;
  return unitPricePiasters * safeQty;
}
