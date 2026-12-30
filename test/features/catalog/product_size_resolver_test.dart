import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/widgets/product_size_resolver.dart';

ProductEntity _buildProduct({
  required String categoryId,
  required String name,
  String unitLabel = '1 Unit',
}) {
  return ProductEntity(
    id: 'prod_test',
    categoryId: categoryId,
    brandId: 'brand_remas',
    name: name,
    subtitle: 'Fresh dairy',
    description: 'Fresh dairy product',
    unitLabel: unitLabel,
    farmLabel: 'Remas Farm',
    pricePiasters: 5000,
    imageAsset: 'assets/images/placeholder.webp',
    stockCount: 10,
    isSpotlight: false,
    isSpecialOffer: false,
    isPopular: false,
    isNewArrival: false,
    isPairingSuggestion: false,
  );
}

void main() {
  group('resolveDefaultProductSizes', () {
    test('returns liquid bottle sizes for milk category', () {
      final product = _buildProduct(
        categoryId: 'milk',
        name: 'Fresh Buffalo Milk',
      );
      final en = resolveDefaultProductSizes(product, isArabic: false);
      final ar = resolveDefaultProductSizes(product, isArabic: true);

      expect(en.map((s) => s.label).toList(), ['500 ml', '1L', '2L']);
      expect(ar.map((s) => s.label).toList(), ['٥٠٠ مل', '١ لتر', '٢ لتر']);
      expect(en[1].multiplier, 1.0);
    });

    test('returns mini bottle sizes when product mentions 250ml or mini', () {
      final product = _buildProduct(
        categoryId: 'milk',
        name: 'Mini Rayeb Bottle 250ml',
      );
      final sizes = resolveDefaultProductSizes(product, isArabic: false);

      expect(sizes.map((s) => s.label).toList(), ['250 ml', '500 ml', '1L']);
    });

    test('returns pack options for yogurt category', () {
      final product = _buildProduct(
        categoryId: 'yogurt',
        name: 'Natural Yogurt',
      );
      final sizes = resolveDefaultProductSizes(product, isArabic: false);

      expect(sizes.map((s) => s.label).toList(), [
        '1 Pack',
        '4-Pack',
        '6-Pack',
      ]);
    });

    test('returns weight units for cheese and other dairy', () {
      final product = _buildProduct(categoryId: 'cheese', name: 'White Cheese');
      final sizes = resolveDefaultProductSizes(product, isArabic: false);

      expect(sizes.map((s) => s.label).toList(), ['250g', '500g', '1 kg']);
    });
  });
}
