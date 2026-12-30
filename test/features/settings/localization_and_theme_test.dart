import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/app/di/app_dependencies.dart';
import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/seed/database_seeder.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/account/presentation/settings_screen.dart';
import 'package:remas_land/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SettingsScreen switches Dark/Light theme and EN/AR language', (
    WidgetTester tester,
  ) async {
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

    await tester.pumpWidget(
      AppDependencies(
        database: db,
        sharedPreferences: sharedPrefs,
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, settings) {
            return MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              locale: settings.locale,
              builder: (context, child) => AppStringsScope(
                locale: settings.locale,
                child: Directionality(
                  textDirection: settings.locale.languageCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
              home: const SettingsScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Initially light + English
    expect(find.text(AppStrings.en.settingsTitle), findsOneWidget);
    expect(find.text(AppStrings.en.lightModeActive), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.light,
    );

    // Toggle Dark Theme
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.darkModeActive), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.dark,
    );
    expect(
      tester.element(find.byType(SettingsScreen)).colors.surface,
      AppColors.darkSurface,
    );

    // Switch Language to Arabic
    await tester.tap(find.text(AppStrings.languageLabelAr));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.ar.settingsTitle), findsOneWidget);
    expect(find.text(AppStrings.ar.darkModeActive), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SettingsScreen))),
      TextDirection.rtl,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  testWidgets(
    'HomeScreen renders Arabic product names and RTL layout in AR mode',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'pref_language_code': 'ar',
        'pref_theme_mode': 'dark',
      });
      final sharedPrefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseSeeder(
        db: db,
        prefs: PrefsService(sharedPrefs),
      ).seedIfNeeded();

      await tester.pumpWidget(
        AppDependencies(
          database: db,
          sharedPreferences: sharedPrefs,
          child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
            builder: (context, settings) {
              return MaterialApp(
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: settings.themeMode,
                locale: settings.locale,
                builder: (context, child) => AppStringsScope(
                  locale: settings.locale,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
                home: const HomeScreen(),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text(AppStrings.ar.deliverToLabel), findsOneWidget);
      expect(find.text(AppStrings.ar.discoverNewProductsTitle), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(HomeScreen))).brightness,
        Brightness.dark,
      );

      // Scroll to Top Rated section and verify Arabic product name appears
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -1000));
      await tester.pump();
      expect(find.text(AppStrings.ar.topRatedItemsTitle), findsOneWidget);
      expect(find.textContaining('ريماس لاند'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets('RemasLandApp restores persisted dark theme and Arabic locale', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'pref_is_logged_in': true,
      'pref_language_code': 'ar',
      'pref_theme_mode': 'dark',
    });
    final sharedPrefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      RemasLandApp(database: db, sharedPreferences: sharedPrefs),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ar.deliverToLabel), findsOneWidget);
    expect(find.text(AppStrings.ar.navHome), findsOneWidget);
    expect(find.text(AppStrings.ar.navCart), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
    await tester.runAsync(db.close);
  });
}
