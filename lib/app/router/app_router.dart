import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/about_us_screen.dart';
import 'package:remas_land/features/account/presentation/addresses_screen.dart';
import 'package:remas_land/features/account/presentation/change_password_screen.dart';
import 'package:remas_land/features/account/presentation/chatbot_screen.dart';
import 'package:remas_land/features/account/presentation/contact_us_screen.dart';
import 'package:remas_land/features/account/presentation/faqs_screen.dart';
import 'package:remas_land/features/account/presentation/favorites_screen.dart';
import 'package:remas_land/features/account/presentation/help_screen.dart';
import 'package:remas_land/features/account/presentation/legal_document_screen.dart';
import 'package:remas_land/features/account/presentation/more_screen.dart';
import 'package:remas_land/features/account/presentation/notifications_screen.dart';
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
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/cart_screen.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';
import 'package:remas_land/features/catalog/presentation/categories_screen.dart';
import 'package:remas_land/features/catalog/presentation/category_products_screen.dart';
import 'package:remas_land/features/catalog/presentation/offers_screen.dart';
import 'package:remas_land/features/catalog/presentation/product_detail_screen.dart';
import 'package:remas_land/features/catalog/presentation/top_rated_screen.dart';
import 'package:remas_land/features/home/presentation/home_screen.dart';
import 'package:remas_land/features/onboarding/presentation/onboarding_screen.dart';
import 'package:remas_land/features/search/presentation/search_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Declarative GoRouter configuration with 4-tab glassy shell:
/// Home (0), Search (1), Cart (2), Profile (3).
GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.routeSplash,
    routes: [
      GoRoute(
        path: AppConstants.routeSplash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppConstants.routeOnboarding,
        builder: (context, state) => const OnboardingScreen(),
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
        builder: (context, state) => ForgotPasswordScreen(
          initialChannel: (state.extra as OtpChannel?) ?? OtpChannel.email,
        ),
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
          // 0: Home (with Offers, Top Rated, Categories nested inside shell)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeHome,
                builder: (context, state) => const HomeScreen(),
              ),
              GoRoute(
                path: AppConstants.routeOffers,
                builder: (context, state) => const OffersScreen(),
              ),
              GoRoute(
                path: AppConstants.routeTopRated,
                builder: (context, state) => const TopRatedScreen(),
              ),
              GoRoute(
                path: AppConstants.routeCategories,
                builder: (context, state) => const CategoriesScreen(),
              ),
              GoRoute(
                path: AppConstants.routeCategory,
                builder: (context, state) {
                  final slug = state.pathParameters['slug'] ?? 'all';
                  return CategoryProductsScreen(slug: slug);
                },
              ),
            ],
          ),
          // 1: Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeSearch,
                builder: (context, state) => const SearchScreen(),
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
          // 3: Profile / More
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
      // Root pushed routes (outside bottom bar)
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
        path: AppConstants.routeChatbot,
        builder: (context, state) => const ChatbotScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeChat,
        builder: (context, state) => const ChatbotScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeNotifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeContactUs,
        builder: (context, state) => const ContactUsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeAboutUs,
        builder: (context, state) => const AboutUsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeFaqs,
        builder: (context, state) => const FaqsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeTerms,
        builder: (context, state) =>
            const LegalDocumentScreen(type: LegalDocumentType.terms),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routePrivacy,
        builder: (context, state) =>
            const LegalDocumentScreen(type: LegalDocumentType.privacy),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppConstants.routeChangePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
    ],
  );
}

class _AppShellScaffold extends StatefulWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<_AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends State<_AppShellScaffold> {
  DateTime? _lastBackPressed;
  bool _navVisible = true;

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.reverse && _navVisible) {
        setState(() => _navVisible = false);
      } else if (notification.direction == ScrollDirection.forward &&
          !_navVisible) {
        setState(() => _navVisible = true);
      }
    }
    return false;
  }

  void _handleBackPress() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }

    if (widget.navigationShell.currentIndex != 0) {
      setState(() => _navVisible = true);
      widget.navigationShell.goBranch(0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPressed != null &&
        now.difference(_lastBackPressed!) <=
            AppConstants.exitPromptDuration) {
      SystemNavigator.pop();
      return;
    }

    _lastBackPressed = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.strings.pressBackAgainToExit),
          duration: AppConstants.exitPromptDuration,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select(
      (CartBloc bloc) => bloc.state.distinctItemCount,
    );
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showNav = _navVisible && !isKeyboardOpen;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
        extendBody: true,
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: Stack(
            children: [
              widget.navigationShell,
              // Floating Remo AI button above the glassy navbar (hidden when keyboard opens)
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                end: 20,
                bottom: showNav
                    ? (bottomPadding > 0 ? bottomPadding + 72 : 78)
                    : (bottomPadding > 0 ? bottomPadding + 16 : 20),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: isKeyboardOpen ? 0.0 : 1.0,
                  child: IgnorePointer(
                    ignoring: isKeyboardOpen,
                    child: const RemoFloatingButton(),
                  ),
                ),
              ),
              // Smooth scroll-hiding & keyboard-hiding glassy floating bottom navbar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  offset: showNav ? Offset.zero : const Offset(0, 1.5),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: showNav ? 1.0 : 0.0,
                    child: IgnorePointer(
                      ignoring: !showNav,
                      child: AppBottomNavBar(
                        currentIndex: widget.navigationShell.currentIndex,
                        cartItemCount: cartCount,
                        onTap: (index) {
                          if (!_navVisible) {
                            setState(() => _navVisible = true);
                          }
                          widget.navigationShell.goBranch(
                            index,
                            initialLocation:
                                index == widget.navigationShell.currentIndex,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
