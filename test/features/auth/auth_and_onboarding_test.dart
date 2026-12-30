import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/reset_password_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'AppTheme and AppTypography use Poppins primary font with Cairo fallback',
    () {
      expect(AppTypography.fontPrimary, 'Poppins');
      expect(AppTypography.fontFallback, 'Cairo');
      expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'Poppins');
      expect(AppTheme.dark.textTheme.bodyMedium?.fontFamily, 'Poppins');
    },
  );

  testWidgets(
    'LoginScreen toggles Mail/Phone tabs and opens channel-specific ForgotPassword',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'pref_has_seen_onboarding': true,
      });
      final sharedPrefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.pumpWidget(
        RemasLandApp(database: db, sharedPreferences: sharedPrefs),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.en.emailAddressOrUsernameHint),
        findsOneWidget,
      );

      // Switch to Phone tab
      await tester.tap(find.text(AppStrings.en.phoneTab));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.en.phoneNumberLabel), findsOneWidget);

      // Tap Forget your password? -> Phone confirmation screen
      await tester.tap(find.text(AppStrings.en.forgetPasswordLink));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.en.enterPhoneToReset), findsOneWidget);

      // Enter phone and send code -> 6-box Phone OTP screen
      await tester.enterText(find.byType(TextFormField).first, '01012345678');
      await tester.tap(find.text(AppStrings.en.sendVerificationCodeButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.en.confirmYourPhoneTitle), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(AppConstants.otpDigitCount));
      expect(find.textContaining('0:5'), findsOneWidget);

      // Fill 6 digits -> auto-navigates to ResetPasswordScreen
      for (var i = 0; i < AppConstants.otpDigitCount; i++) {
        await tester.enterText(find.byType(TextField).at(i), '${i + 1}');
      }
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.en.changeYourPasswordButton), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 4));
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'RegisterScreen validates confirm password and opens 6-digit email OTP',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'pref_has_seen_onboarding': true,
      });
      final sharedPrefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.pumpWidget(
        RemasLandApp(database: db, sharedPreferences: sharedPrefs),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();

      // Navigate to RegisterScreen
      await tester.tap(find.text(AppStrings.en.signUpShort));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.en.signUpCtaButton), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Samy');
      await tester.enterText(find.byType(TextFormField).at(1), 'samy@remas.eg');
      await tester.enterText(find.byType(TextFormField).at(2), 'Secret@123');
      await tester.enterText(find.byType(TextFormField).at(3), 'Secret@123');
      await tester.tap(find.text(AppStrings.en.signUpCtaButton));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.en.confirmYourEmailTitle), findsOneWidget);
      expect(find.byType(OtpVerificationScreen), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(AppConstants.otpDigitCount));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 4));
      await tester.runAsync(db.close);
    },
  );

  testWidgets('ResetPasswordScreen enforces 5 password rules before submit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => AppStringsScope(
          locale: const Locale('en'),
          child: child ?? const SizedBox.shrink(),
        ),
        home: const ResetPasswordScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Weak password triggers snackbar error
    await tester.enterText(find.byType(TextFormField).at(0), 'weak');
    await tester.enterText(find.byType(TextFormField).at(1), 'weak');
    await tester.tap(find.text(AppStrings.en.changeYourPasswordButton));
    await tester.pump();

    expect(find.text(AppStrings.en.passwordRequirementsError), findsOneWidget);
  });
}
