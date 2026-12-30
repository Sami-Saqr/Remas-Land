import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/features/account/domain/user_gender.dart';
import 'package:remas_land/features/cart/data/order_number_generator.dart';
import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/domain/order_status.dart';
import 'package:remas_land/features/cart/domain/promo_discount_type.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/search/domain/product_search_filter.dart';
import 'package:remas_land/features/search/presentation/widgets/search_filter_sheet.dart';

ProductEntity _product({
  required String id,
  required String name,
  required String categoryId,
  required int pricePiasters,
  double? rating,
}) {
  return ProductEntity(
    id: id,
    categoryId: categoryId,
    brandId: 'brand_remas',
    name: name,
    subtitle: 'Fresh',
    description: 'Fresh dairy',
    unitLabel: '1L',
    farmLabel: 'Remas Farm',
    pricePiasters: pricePiasters,
    imageAsset: 'assets/images/placeholder.webp',
    stockCount: 10,
    isSpotlight: false,
    isSpecialOffer: false,
    isPopular: false,
    isNewArrival: false,
    isPairingSuggestion: false,
    rating: rating,
  );
}

void main() {
  group('OrderStatus', () {
    test(
      'maps storage values and tracking steps identically to legacy strings',
      () {
        expect(OrderStatus.fromStorage('preparing'), OrderStatus.preparing);
        expect(OrderStatus.fromStorage('on_the_way'), OrderStatus.onTheWay);
        expect(OrderStatus.fromStorage('delivered'), OrderStatus.delivered);
        expect(OrderStatus.fromStorage('cancelled'), OrderStatus.cancelled);
        expect(OrderStatus.fromStorage('unknown'), OrderStatus.onTheWay);

        expect(OrderStatus.preparing.trackingStepIndex, 1);
        expect(OrderStatus.onTheWay.trackingStepIndex, 2);
        expect(OrderStatus.delivered.trackingStepIndex, 3);
        expect(OrderStatus.preparing.isActive, isTrue);
        expect(OrderStatus.delivered.isActive, isFalse);
      },
    );
  });

  group('PromoDiscountType & DiscountStrategy', () {
    test(
      'percentage strategy truncates identically and clamps to subtotal',
      () {
        const promo = PromoCodeEntity(
          code: 'FRESH10',
          title: '10% Off',
          description: '10% off order',
          discountType: 'percent',
          discountValue: 10,
          minOrderPiasters: 0,
          isActive: true,
        );
        expect(promo.resolvedDiscountType, PromoDiscountType.percent);
        expect(promo.calculateDiscountPiasters(12345), 1234);
        expect(promo.calculateDiscountPiasters(0), 0);
      },
    );

    test('fixed strategy clamps discount to subtotal', () {
      const promo = PromoCodeEntity(
        code: 'SAVE50',
        title: '50 EGP Off',
        description: '50 EGP off',
        discountType: 'fixed',
        discountValue: 5000,
        minOrderPiasters: 0,
        isActive: true,
      );
      expect(promo.resolvedDiscountType, PromoDiscountType.fixed);
      expect(promo.calculateDiscountPiasters(8000), 5000);
      expect(promo.calculateDiscountPiasters(3000), 3000);
    });
  });

  group('OrderNumberGenerator', () {
    test('generates unique 12-digit numeric order numbers per instance', () {
      final generator = OrderNumberGenerator();
      final now = DateTime(2026, 12, 30, 12);
      final first = generator.nextOrderNumber(now);
      final second = generator.nextOrderNumber(now);

      expect(first.length, 12);
      expect(second.length, 12);
      expect(int.tryParse(first), isNotNull);
      expect(first, isNot(second));
    });
  });

  group('UserGender', () {
    test('preserves Male/Female storage strings and localizes labels', () {
      expect(UserGender.fromStorage('Male'), UserGender.male);
      expect(UserGender.fromStorage('Female'), UserGender.female);
      expect(UserGender.male.storageValue, 'Male');
      expect(UserGender.female.storageValue, 'Female');
      expect(UserGender.male.localizedLabel(isArabic: true), 'ذكر');
      expect(UserGender.female.localizedLabel(isArabic: true), 'أنثى');
    });
  });

  group('ProductSearchFilter', () {
    final catalog = [
      _product(
        id: '1',
        name: 'Buffalo Milk',
        categoryId: 'milk',
        pricePiasters: 4500,
        rating: 4.9,
      ),
      _product(
        id: '2',
        name: 'Natural Yogurt',
        categoryId: 'yogurt',
        pricePiasters: 1500,
        rating: 4.5,
      ),
      _product(
        id: '3',
        name: 'White Cheese',
        categoryId: 'cheese',
        pricePiasters: 9500,
        rating: 4.7,
      ),
    ];

    test('filters by category and EGP price bounds', () {
      final result = ProductSearchFilter.apply(
        products: catalog,
        options: const SearchFilterOptions(minPriceEgp: 20, maxPriceEgp: 60),
      );
      expect(result.map((p) => p.id).toList(), ['1']);
    });

    test('sorts by price low-to-high and popularity', () {
      final byPrice = ProductSearchFilter.apply(
        products: catalog,
        options: const SearchFilterOptions(
          sortBy: SearchSortOption.priceLowToHigh,
        ),
      );
      expect(byPrice.map((p) => p.id).toList(), ['2', '1', '3']);

      final byPopularity = ProductSearchFilter.apply(
        products: catalog,
        options: const SearchFilterOptions(),
      );
      expect(byPopularity.map((p) => p.id).toList(), ['1', '3', '2']);
    });
  });
}
