import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('RemasLandApp renders 5-tab shell and switches tabs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      RemasLandApp(
        database: db,
        sharedPreferences: sharedPrefs,
      ),
    );
    // Splash screen transitions smoothly to Onboarding on fresh install
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.onboardingTitle1), findsOneWidget);

    // Advance through the 3 onboarding slides to Login
    await tester.tap(find.text(AppStrings.en.nextButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.onboardingTitle2), findsOneWidget);

    await tester.tap(find.text(AppStrings.en.nextButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.onboardingTitle3), findsOneWidget);

    await tester.tap(find.text(AppStrings.en.startNowButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.en.loginButton), findsOneWidget);

    // Fill required fields & tap Login
    await tester.enterText(find.byType(TextFormField).at(0), 'user@remas.eg');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text(AppStrings.en.loginButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(AppStrings.en.deliverToLabel), findsOneWidget);
    expect(find.text(AppStrings.en.navHome), findsOneWidget);
    expect(find.text(AppStrings.en.navCategory), findsOneWidget);
    expect(find.text(AppStrings.en.navCart), findsOneWidget);
    expect(find.text(AppStrings.en.navChatbot), findsOneWidget);
    expect(find.text(AppStrings.en.navProfile), findsOneWidget);

    await tester.tap(find.text(AppStrings.en.navProfile));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(AppStrings.en.navProfile), findsAtLeastNWidgets(1));

    await tester.tap(find.text(AppStrings.en.navCart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(AppStrings.en.myCartTitle), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
    await tester.runAsync(db.close);
  });

  testWidgets('Shared stepper and empty state widgets work', (
    WidgetTester tester,
  ) async {
    var qty = 1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  AppQuantityStepper(
                    quantity: qty,
                    onDecrement: () => setState(() => qty--),
                    onIncrement: () => setState(() => qty++),
                  ),
                  const Expanded(child: AppEmptyView()),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    expect(find.text(AppStrings.en.emptyListTitle), findsOneWidget);
  });

  testWidgets('Auto-login goes directly to Home when logged in and double-back prompts exit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'pref_is_logged_in': true});
    final sharedPrefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      RemasLandApp(
        database: db,
        sharedPreferences: sharedPrefs,
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    // Skipped Login and landed directly on Home
    expect(find.text(AppStrings.en.deliverToLabel), findsOneWidget);
    expect(find.text('SIGN IN'), findsNothing);

    // Pressing back once on Home shows double-tap exit prompt
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(AppStrings.en.pressBackAgainToExit), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
    await tester.runAsync(db.close);
  });
}
