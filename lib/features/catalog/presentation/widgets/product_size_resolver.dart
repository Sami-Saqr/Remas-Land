import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// A display size option with its price multiplier relative to the base product.
typedef ProductSizeOption = ({String label, double multiplier});

/// Computes fallback size options for products that do not define multiple
/// database variants.
List<ProductSizeOption> resolveDefaultProductSizes(
  ProductEntity product, {
  required bool isArabic,
}) {
  final category = product.categoryId.toLowerCase();
  final searchableText =
      '${product.name} ${product.nameAr} ${product.unitLabel} ${product.unitLabelAr}'
          .toLowerCase();

  final isLiquidDrink =
      category == 'milk' ||
      searchableText.contains('rayeb') ||
      searchableText.contains('رايب') ||
      searchableText.contains('milk') ||
      searchableText.contains('حليب') ||
      searchableText.contains('ml') ||
      searchableText.contains('مل') ||
      searchableText.contains('bottle') ||
      searchableText.contains('زجاجة');

  if (isLiquidDrink) {
    if (searchableText.contains('250') ||
        searchableText.contains('mini') ||
        searchableText.contains('ميني')) {
      return [
        (label: isArabic ? '٢٥٠ مل' : '250 ml', multiplier: 1.0),
        (label: isArabic ? '٥٠٠ مل' : '500 ml', multiplier: 1.8),
        (label: isArabic ? '١ لتر' : '1L', multiplier: 3.2),
      ];
    }
    return [
      (label: isArabic ? '٥٠٠ مل' : '500 ml', multiplier: 0.6),
      (label: isArabic ? '١ لتر' : '1L', multiplier: 1.0),
      (label: isArabic ? '٢ لتر' : '2L', multiplier: 1.85),
    ];
  }

  if (category == 'yogurt') {
    return [
      (label: isArabic ? 'عبوة واحدة' : '1 Pack', multiplier: 1.0),
      (label: isArabic ? 'عبوة ٤ أكواب' : '4-Pack', multiplier: 3.8),
      (label: isArabic ? 'عبوة ٦ أكواب' : '6-Pack', multiplier: 5.5),
    ];
  }

  if (category == 'desserts' || category == 'ice-cream') {
    if (searchableText.contains('jar') || searchableText.contains('برطمان')) {
      return [
        (label: isArabic ? '٣٥٠ جم' : '350g', multiplier: 1.0),
        (label: isArabic ? '٥٠٠ جم' : '500g', multiplier: 1.35),
        (label: isArabic ? '١ كجم' : '1 kg', multiplier: 2.5),
      ];
    }
    return [
      (label: isArabic ? 'عبوة واحدة' : '1 Pack', multiplier: 1.0),
      (label: isArabic ? 'عبوتان' : '2-Pack', multiplier: 1.9),
      (label: isArabic ? 'علبة عائلية' : 'Family Box', multiplier: 3.4),
    ];
  }

  // Cheese, butter, qishta, morta, spreads, salads, sauces use weight units.
  return [
    (label: isArabic ? '٢٥٠ جم' : '250g', multiplier: 1.0),
    (label: isArabic ? '٥٠٠ جم' : '500g', multiplier: 1.85),
    (label: isArabic ? '١ كجم' : '1 kg', multiplier: 3.4),
  ];
}
