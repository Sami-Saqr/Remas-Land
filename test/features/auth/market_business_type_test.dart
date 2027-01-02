import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/auth/domain/market_business_type.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:remas_land/features/auth/presentation/market_business_type_screen.dart';
import 'package:remas_land/features/auth/presentation/register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('MarketBusinessType & Register flow', () {
    test('serializes and localizes all 6 choices in EN and AR', () {
      expect(MarketBusinessType.values.length, 6);
      for (final type in MarketBusinessType.values) {
        expect(MarketBusinessType.fromStorage(type.storageValue), type);
        expect(type.localizedTitle(isArabic: false), isNotEmpty);
        expect(type.localizedTitle(isArabic: true), isNotEmpty);
        expect(type.localizedSubtitle(isArabic: false), isNotEmpty);
        expect(type.localizedSubtitle(isArabic: true), isNotEmpty);
      }
      expect(
        MarketBusinessType.wholesale.localizedTitle(isArabic: true),
        'تاجر جملة',
      );
      expect(
        MarketBusinessType.supermarket.localizedTitle(isArabic: false),
        'Supermarket',
      );
    });

    testWidgets(
      'RegisterScreen shows Continue with Apple and Market choice returns to Register',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = PrefsService(await SharedPreferences.getInstance());
        final authCubit = AuthCubit(prefs);

        final router = GoRouter(
          initialLocation: AppConstants.routeRegister,
          routes: [
            GoRoute(
              path: AppConstants.routeRegister,
              builder: (_, _) => const RegisterScreen(),
            ),
            GoRoute(
              path: AppConstants.routeMarketBusinessType,
              builder: (_, state) => MarketBusinessTypeScreen(
                initialSelection: state.extra as MarketBusinessType?,
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          BlocProvider<AuthCubit>.value(
            value: authCubit,
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
              builder: (context, child) => AppStringsScope(
                locale: const Locale('en'),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Continue with Apple'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);

        // Tap Market -> navigates to MarketBusinessTypeScreen
        await tester.tap(find.text('Market'));
        await tester.pumpAndSettle();

        expect(find.text('Wholesale'), findsOneWidget);
        expect(find.text('Supermarket'), findsOneWidget);
        expect(find.text('Dairy Shop'), findsOneWidget);

        // Select Supermarket -> pops back to RegisterScreen with state updated
        await tester.ensureVisible(find.text('Supermarket'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Supermarket'));
        await tester.pumpAndSettle();

        expect(find.text('Next'), findsOneWidget);
        expect(authCubit.state.accountType, UserAccountType.market);
        expect(
          authCubit.state.marketBusinessType,
          MarketBusinessType.supermarket,
        );
        expect(prefs.getMarketBusinessType(), 'supermarket');

        await authCubit.close();
      },
    );
  });
}
