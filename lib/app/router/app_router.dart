import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/addresses_screen.dart';
import 'package:remas_land/features/account/presentation/chatbot_screen.dart';
import 'package:remas_land/features/account/presentation/favorites_screen.dart';
import 'package:remas_land/features/account/presentation/help_screen.dart';
import 'package:remas_land/features/account/presentation/more_screen.dart';
import 'package:remas_land/features/account/presentation/orders_screen.dart';
import 'package:remas_land/features/account/presentation/profile_screen.dart';
import 'package:remas_land/features/account/presentation/promos_screen.dart';
import 'package:remas_land/features/account/presentation/rewards_screen.dart';
import 'package:remas_land/features/account/presentation/settings_screen.dart';
import 'package:remas_land/features/auth/presentation/forgot_password_screen.dart';
import 'package:remas_land/features/auth/presentation/login_screen.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';
import 'package:remas_land/features/auth/presentation/register_screen.dart';
import 'package:remas_land/features/auth/presentation/reset_password_screen.dart';
import 'package:remas_land/features/auth/presentation/splash_screen.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';
import 'package:remas_land/features/cart/presentation/cart_screen.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';
import 'package:remas_land/features/catalog/presentation/categories_screen.dart';
import 'package:remas_land/features/catalog/presentation/category_products_screen.dart';
import 'package:remas_land/features/catalog/presentation/product_detail_screen.dart';
import 'package:remas_land/features/home/presentation/home_screen.dart';
import 'package:remas_land/features/search/presentation/search_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Line-count badge (distinct SKUs) so it matches badge and "My Cart (N items)".
final cartLineCountProvider = Provider<int>((ref) {
  return ref.watch(cartSummaryProvider).value?.distinctItemCount ?? 0;
});

/// Live cart badge count provider — uses distinct SKU line count.
final cartBadgeCountProvider = Provider<int>((ref) {
  return ref.watch(cartLineCountProvider);
});

/// Declarative GoRouter configuration with 5-tab shell (Home, Category, Cart, Chatbot, Profile).
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.routeSplash,
    routes: [
      GoRoute(
        path: AppConstants.routeSplash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppConstants.routeLogin,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 650),
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: AppConstants.routeRegister,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 450),
          child: const RegisterScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.08, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: AppConstants.routeForgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppConstants.routeVerifyOtp,
        builder: (context, state) => OtpVerificationScreen(
          args: state.extra as OtpVerificationArgs?,
        ),
      ),
      GoRoute(
        path: AppConstants.routeResetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          // 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeHome,
                builder: (context, state) => const HomeScreen(),
              ),
              GoRoute(
                path: AppConstants.routeCategory,
                builder: (context, state) {
                  final slug = state.pathParameters['slug'] ?? 'all';
                  return CategoryProductsScreen(slug: slug);
                },
              ),
              GoRoute(
                path: AppConstants.routeSearch,
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          // 1: Category
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeCategories,
                builder: (context, state) => const CategoriesScreen(),
              ),
            ],
          ),
          // 2: Cart
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeCart,
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          // 3: Chatbot
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeChatbot,
                builder: (context, state) => const ChatbotScreen(),
              ),
            ],
          ),
          // 4: More & Account
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeMore,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      // Deeper pushed screens outside the shell (hide bottom bar)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeProduct,
        builder: (context, state) => ProductDetailScreen(
          productId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeCheckout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeOrders,
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeProfile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeAddresses,
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeRewards,
        builder: (context, state) => const RewardsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeFavorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routePromos,
        builder: (context, state) => const PromosScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeSettings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeHelp,
        builder: (context, state) => const HelpScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeChat,
        builder: (context, state) => const ChatbotScreen(),
      ),
    ],
  );
});

class _AppShellScaffold extends ConsumerStatefulWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends ConsumerState<_AppShellScaffold> {
  DateTime? _lastBackPressed;

  void _handleBackPress() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }

    if (widget.navigationShell.currentIndex != 0) {
      widget.navigationShell.goBranch(0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPressed != null &&
        now.difference(_lastBackPressed!) <= const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }

    _lastBackPressed = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppStrings.pressBackAgainToExit),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartBadgeCountProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
        extendBody: true,
        body: widget.navigationShell,
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: widget.navigationShell.currentIndex,
          cartItemCount: cartCount,
          onTap: (index) {
            widget.navigationShell.goBranch(
              index,
              initialLocation: index == widget.navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}
