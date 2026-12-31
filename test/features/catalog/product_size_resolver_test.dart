import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/widgets/product_size_resolver.dart';

ProductEntity _buildProduct({
  required String categoryId,
  required String name,
  String unitLabel = '1L Bottle',
  int pricePiasters = 4800,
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
    pricePiasters: pricePiasters,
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
  group('resolveProductSizes', () {
    test('1L milk defaults to 1L (1.0x) with proportional 500ml (0.5x) and 2L (2.0x)', () {
      final product = _buildProduct(
        categoryId: 'milk',
        name: 'Fresh Milk',
        unitLabel: '1L Chilled Bottle',
      );
      final resolved = resolveProductSizes(product, isArabic: false);

      expect(resolved.defaultIndex, 1);
      expect(resolved.options.map((s) => s.label).toList(), [
        '500 ml',
        '1L',
        '2L',
      ]);
      expect(resolved.options.map((s) => s.multiplier).toList(), [
        0.5,
        1.0,
        2.0,
      ]);
      // Exact seed price at default size:
      expect(
        (product.pricePiasters *
                resolved.options[resolved.defaultIndex].multiplier)
            .round(),
        4800,
      );
      // 500 ml = 24.00 EGP, 2L = 96.00 EGP:
      expect(
        (product.pricePiasters * resolved.options[0].multiplier).round(),
        2400,
      );
      expect(
        (product.pricePiasters * resolved.options[2].multiplier).round(),
        9600,
      );
    });

    test(
      '250ml milk defaults to 250ml (1.0x) with 500ml (2.0x) and 1L (4.0x)',
      () {
        final product = _buildProduct(
          categoryId: 'milk',
          name: 'Banana Milk',
          unitLabel: '250ml Bottle',
          pricePiasters: 2400,
        );
        final resolved = resolveProductSizes(product, isArabic: false);

        expect(resolved.defaultIndex, 0);
        expect(resolved.options.map((s) => s.label).toList(), [
          '250 ml',
          '500 ml',
          '1L',
        ]);
        expect(resolved.options.map((s) => s.multiplier).toList(), [
          1.0,
          2.0,
          4.0,
        ]);
      },
    );

    test(
      '500g cheese defaults to 500g (1.0x) with 250g (0.5x) and 1 kg (2.0x)',
      () {
        final product = _buildProduct(
          categoryId: 'cheese',
          name: 'Feta Cheese',
          unitLabel: '500g Tub',
          pricePiasters: 5500,
        );
        final resolved = resolveProductSizes(product, isArabic: false);

        expect(resolved.defaultIndex, 1);
        expect(resolved.options.map((s) => s.label).toList(), [
          '250g',
          '500g',
          '1 kg',
        ]);
        expect(resolved.options.map((s) => s.multiplier).toList(), [
          0.5,
          1.0,
          2.0,
        ]);
      },
    );

    test(
      '250g salad defaults to 250g (1.0x) with 500g (2.0x) and 1 kg (4.0x)',
      () {
        final product = _buildProduct(
          categoryId: 'salad',
          name: 'Chef Salad',
          unitLabel: '250g Fresh Tub',
          pricePiasters: 4500,
        );
        final resolved = resolveProductSizes(product, isArabic: false);

        expect(resolved.defaultIndex, 0);
        expect(resolved.options.map((s) => s.multiplier).toList(), [
          1.0,
          2.0,
          4.0,
        ]);
      },
    );

    test(
      'yogurt defaults to 1 Pack (1.0x) with 4-Pack (4.0x) and 6-Pack (6.0x)',
      () {
        final product = _buildProduct(
          categoryId: 'yogurt',
          name: 'Greek Yogurt',
          unitLabel: '170g Chilled Cup',
          pricePiasters: 3800,
        );
        final resolved = resolveProductSizes(product, isArabic: false);

        expect(resolved.defaultIndex, 0);
        expect(resolved.options.map((s) => s.label).toList(), [
          '1 Pack',
          '4-Pack',
          '6-Pack',
        ]);
        expect(resolved.options.map((s) => s.multiplier).toList(), [
          1.0,
          4.0,
          6.0,
        ]);
      },
    );

    test('quantity multiplies unit price proportionally', () {
      expect(
        calculateDisplayedProductTotalPiasters(
          unitPricePiasters: 4800,
          quantity: 1,
        ),
        4800,
      );
      expect(
        calculateDisplayedProductTotalPiasters(
          unitPricePiasters: 4800,
          quantity: 3,
        ),
        14400,
      );
    });
  });
}
