import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:remas_land/app/di/app_dependencies.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/seed/database_seeder.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/catalog/presentation/product_detail_screen.dart';
import 'package:remas_land/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'HomeScreen hides star ratings when product and offer ratings are null',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final sharedPrefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseSeeder(
        db: db,
        prefs: PrefsService(sharedPrefs),
      ).seedIfNeeded();

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: '/category/:slug',
            builder: (_, _) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/product/:id',
            builder: (_, _) => const SizedBox.shrink(),
          ),
        ],
      );

      await tester.pumpWidget(
        AppDependencies(
          database: db,
          sharedPreferences: sharedPrefs,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Scroll through HomeNewOffersSection & HomeProductRailSection.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump();

      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'ProductDetailScreen hides null rating and shows multi-variant selector with real prices',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final sharedPrefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseSeeder(
        db: db,
        prefs: PrefsService(sharedPrefs),
      ).seedIfNeeded();

      // Insert a synced product with null rating and 2 active variants.
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sb_cat_milk',
              slug: const Value('milk'),
              name: 'Milk',
              subtitle: 'Milk',
              imageAsset: '',
              bannerTitle: 'Milk',
              bannerSubtitle: '',
              bannerBadge: '',
              bannerDiscountText: '',
            ),
          );
      await db
          .into(db.brands)
          .insert(
            BrandsCompanion.insert(
              id: 'sb_brand_remas',
              name: 'Remas Lab',
              subtitle: 'Artisanal',
              bgColorHex: 0xFF2563EB,
              textColorHex: 0xFFFFFFFF,
            ),
          );
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              id: 'sb_prod_multi',
              name: 'Fresh Buffalo Milk',
              subtitle: 'Farm Milk',
              description: 'Pure pasteurized milk',
              categoryId: 'sb_cat_milk',
              brandId: 'sb_brand_remas',
              farmLabel: 'Remas Farm',
              unitLabel: '1 Liter',
              pricePiasters: 5000,
              imageAsset: '',
              rating: const Value(null),
              reviewCount: const Value(null),
            ),
          );
      await db
          .into(db.productVariants)
          .insert(
            ProductVariantsCompanion.insert(
              id: 'sb_var_1',
              productId: 'sb_prod_multi',
              label: '1 Liter',
              labelAr: const Value('١ لتر'),
              pricePiasters: 5000,
              sortOrder: const Value(1),
              isDefault: const Value(true),
            ),
          );
      await db
          .into(db.productVariants)
          .insert(
            ProductVariantsCompanion.insert(
              id: 'sb_var_2',
              productId: 'sb_prod_multi',
              label: '1.5 Liter',
              labelAr: const Value('١.٥ لتر'),
              pricePiasters: 6800,
              sortOrder: const Value(2),
            ),
          );

      await tester.pumpWidget(
        AppDependencies(
          database: db,
          sharedPreferences: sharedPrefs,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ProductDetailScreen(productId: 'sb_prod_multi'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Null rating is hidden.
      expect(find.byIcon(Icons.star), findsNothing);

      // Real variant chips appear instead of hardcoded 250g/500g/1kg/2kg.
      expect(find.text('1 Liter'), findsOneWidget);
      expect(find.text('1.5 Liter'), findsOneWidget);
      expect(find.text('250g'), findsNothing);
      expect(find.textContaining('50 EGP'), findsWidgets);

      // Selecting 1.5 Liter updates price to 68 EGP.
      await tester.tap(find.text('1.5 Liter'));
      await tester.pumpAndSettle();
      expect(find.textContaining('68 EGP'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );
}
