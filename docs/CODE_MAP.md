# Remas Land — Code Map & Developer Navigation Guide

Use this table to locate any feature's screen, state management, data layer, models, and route in seconds.

## Feature & Screen Map

| Feature | Screen Widget (`lib/features/...`) | State / Logic | Data / Repository | Models / Entities | Route (`AppConstants`) |
| --- | --- | --- | --- | --- | --- |
| **Auth / Splash** | `auth/presentation/splash_screen.dart` | `auth/presentation/cubit/auth_cubit.dart` | `core/storage/prefs_service.dart` | `AuthState` (in `auth_cubit.dart`) | `routeSplash` (`/splash`) |
| **Onboarding** | `onboarding/presentation/onboarding_screen.dart` | `auth/presentation/cubit/auth_cubit.dart` | `core/storage/prefs_service.dart` | — | `routeOnboarding` (`/onboarding`) |
| **Auth / Login** | `auth/presentation/login_screen.dart` | `auth/presentation/cubit/auth_cubit.dart` | `core/storage/prefs_service.dart` | `AccountType` (`customer`/`market`) | `routeLogin` (`/login`) |
| **Auth / Register** | `auth/presentation/register_screen.dart`, `market_business_type_screen.dart` | `auth/presentation/cubit/auth_cubit.dart` | `core/storage/prefs_service.dart` | `auth/domain/market_business_type.dart` | `routeRegister` (`/register`), `routeMarketBusinessType` (`/register/market-type`) |
| **Auth / Recovery** | `auth/presentation/forgot_password_screen.dart`, `otp_verification_screen.dart`, `reset_password_screen.dart` | Local widget state + `AuthCubit` | — | `OtpChannel`, `OtpVerificationArgs` | `routeForgotPassword`, `routeVerifyOtp`, `routeResetPassword` |
| **Home (Consumer & Market)** | `home/presentation/home_screen.dart`, `market_home_screen.dart` | `home/presentation/bloc/home_bloc.dart` | `home/data/home_repository_impl.dart`, `core/supabase/supabase_sync_service.dart` | `home/domain/home_feed_entity.dart`, `banner_entity.dart` | `routeHome` (`/home`) |
| **Catalog / Categories** | `catalog/presentation/categories_screen.dart`, `category_products_screen.dart` | `catalog/presentation/bloc/catalog_bloc.dart`, `category_products_bloc.dart` | `catalog/data/catalog_repository_impl.dart` | `catalog/domain/category_entity.dart`, `product_entity.dart`, `brand_entity.dart` | `routeCategories` (`/categories`), `routeCategory` (`/category/:slug`) |
| **Catalog / Offers & Top Rated** | `catalog/presentation/offers_screen.dart`, `top_rated_screen.dart` | `HomeBloc`, `CatalogBloc` | `catalog/data/catalog_repository_impl.dart` | `ProductEntity`, `BannerEntity` | `routeOffers` (`/offers`), `routeTopRated` (`/top-rated`) |
| **Product Detail** | `catalog/presentation/product_detail_screen.dart` | `catalog/presentation/bloc/product_detail_bloc.dart`, `CatalogBloc`, `CartBloc` | `catalog/data/catalog_repository_impl.dart`, `catalog/data/supabase_products_service.dart` | `ProductEntity`, `catalog/domain/product_variant_entity.dart` | `routeProduct` (`/product/:id`) |
| **Search** | `search/presentation/search_screen.dart` (+ `widgets/search_filter_sheet.dart`) | `search/presentation/bloc/search_bloc.dart` (300ms debounce), `search/domain/product_search_filter.dart` | `search/data/search_repository_impl.dart` | `search/domain/search_query_entity.dart`, `ProductEntity` | `routeSearch` (`/search`) |
| **Cart** | `cart/presentation/cart_screen.dart` (+ `widgets/cart_filled_view_widget.dart`, `cart_empty_view_widget.dart`) | `cart/presentation/bloc/cart_bloc.dart` | `cart/data/cart_repository_impl.dart`, `core/database/daos/cart_dao.dart` | `cart/domain/cart_item_entity.dart`, `promo_discount_type.dart` | `routeCart` (`/cart`) |
| **Checkout & Payment** | `cart/presentation/checkout_screen.dart`, `available_cards_screen.dart`, `add_card_screen.dart`, `payment_otp_screen.dart`, `payment_failed_screen.dart` | `cart/presentation/bloc/orders_bloc.dart`, `CartBloc`, `AccountBloc` | `cart/data/orders_repository_impl.dart`, `order_number_generator.dart`, `core/database/daos/orders_dao.dart` | `cart/domain/order_entity.dart`, `order_status.dart` | `routeCheckout` (`/checkout`) |
| **Orders & Tracking** | `account/presentation/orders_screen.dart`, `order_details_screen.dart`, `track_order_screen.dart` | `cart/presentation/bloc/orders_bloc.dart` | `cart/data/orders_repository_impl.dart` | `OrderEntity`, `OrderItemEntity` | `routeOrders` (`/orders`) |
| **Account Hub & Profile** | `account/presentation/more_screen.dart`, `profile_screen.dart`, `change_password_screen.dart` | `account/presentation/bloc/account_bloc.dart`, `AppSettingsCubit`, `AuthCubit` | `account/data/account_repository_impl.dart`, `core/database/daos/account_dao.dart` | `account/domain/account_entity.dart`, `user_gender.dart` | `routeMore` (`/more`), `routeProfile` (`/account/profile`), `routeChangePassword` |
| **Addresses** | `account/presentation/addresses_screen.dart`, `add_address_screen.dart`, `choose_location_map_screen.dart` | `AccountBloc` | `account/data/account_repository_impl.dart` | `AddressEntity` (in `account_entity.dart`) | `routeAddresses` (`/addresses`) |
| **Favorites, Promos & Rewards** | `account/presentation/favorites_screen.dart`, `promos_screen.dart`, `rewards_screen.dart` | `CatalogBloc`, `CartBloc`, `WalletBloc` | `CatalogRepositoryImpl`, `CartRepositoryImpl`, `wallet/data/wallet_repository_impl.dart` | `ProductEntity`, `PromoCodeEntity`, `wallet/domain/wallet_entity.dart` | `routeFavorites`, `routePromos`, `routeRewards` |
| **Settings & Notifications** | `account/presentation/settings_screen.dart`, `notifications_screen.dart` | `app/theme/app_settings_cubit.dart`, `PrefsService` | `core/storage/prefs_service.dart` | `AppSettingsState`, `NotificationItem` | `routeSettings`, `routeNotifications` |
| **Support & AI Assistant** | `account/presentation/help_screen.dart`, `faqs_screen.dart`, `contact_us_screen.dart`, `about_us_screen.dart`, `legal_document_screen.dart`, `chatbot_screen.dart` | Local state + `AccountBloc` | — | `LegalDocumentType` | `routeHelp`, `routeFaqs`, `routeContactUs`, `routeAboutUs`, `routeTerms`, `routePrivacy`, `routeChatbot` |

---

## How Do I…?

### 1. Change a color or text style?
- **Colors**: Edit tokens in [app_colors.dart](../lib/app/theme/app_colors.dart) and light/dark semantic mappings in [app_theme_colors.dart](../lib/app/theme/app_theme_colors.dart). Access them in widgets via `context.colors` or `AppColors.*`.
- **Typography**: Edit styles in [app_typography.dart](../lib/app/theme/app_typography.dart) (`AppTypography.fontPrimary` is `Cairo` with `Poppins` fallback).
- **Spacing / Radii / Shadows**: Edit [app_spacing.dart](../lib/app/theme/app_spacing.dart), [app_radii.dart](../lib/app/theme/app_radii.dart), or [app_shadows.dart](../lib/app/theme/app_shadows.dart).

### 2. Add or modify a product card?
- **Search & Categories 2-column grid card**: Edit the shared [AppProductGridCard](../lib/core/widgets/app_product_grid_card.dart) (exported from `lib/core/widgets/widgets.dart`).
- **Home product rails & grids**: Edit `lib/features/home/presentation/widgets/home_product_rail_widget.dart`, `home_recommended_grid_widget.dart`, or `market_wholesale_grid_widget.dart`.

### 3. Add or change a database query or Supabase sync endpoint?
- **Local SQLite schema/queries**: Add/edit Drift tables under `lib/core/database/tables/`, queries in the matching DAO under `lib/core/database/daos/`, and run `dart run build_runner build --delete-conflicting-outputs`.
- **Supabase remote sync**: Edit `lib/core/supabase/supabase_sync_service.dart` (categories, brands, banners, promos, settings) or `lib/features/catalog/data/supabase_products_service.dart` (products & variants).

### 4. Add a new screen?
1. Add the route constant to [app_constants.dart](../lib/core/constants/app_constants.dart).
2. Create `lib/features/<feature>/presentation/<name>_screen.dart` (keep it under ~300 lines; put sub-sections in `presentation/widgets/`).
3. Register the `GoRoute` in [app_router.dart](../lib/app/router/app_router.dart) — inside `StatefulShellRoute` if the bottom nav bar should stay visible, or with `parentNavigatorKey: _rootNavigatorKey` for full-screen pushed routes.
4. Add any new dependencies/BLoCs to [app_dependencies.dart](../lib/app/di/app_dependencies.dart) (or scope a `BlocProvider` to the screen if ephemeral).

### 5. Change checkout totals, shipping, or promo calculations?
- **Repository totals (persisted to orders)**: Edit `CartRepositoryImpl._buildSummary()` in [cart_repository_impl.dart](../lib/features/cart/data/cart_repository_impl.dart) and fee defaults in [app_constants.dart](../lib/core/constants/app_constants.dart) (`standardDeliveryFeePiasters`, `coldPackagingFeePiasters`).
- **Cart / Checkout UI summary display**: Edit [cart_filled_view_widget.dart](../lib/features/cart/presentation/widgets/cart_filled_view_widget.dart) and [checkout_screen.dart](../lib/features/cart/presentation/checkout_screen.dart). *(Note: both UI screens currently display free shipping and local promo discount — keep them in sync with `CartRepositoryImpl` when updating pricing rules.)*

### 6. Change an Arabic or English string?
- Add the getter to [app_strings.dart](../lib/core/constants/app_strings.dart), then implement both translations in [app_strings_ar.dart](../lib/core/constants/app_strings_ar.dart) and [app_strings_en.dart](../lib/core/constants/app_strings_en.dart). Access it in widgets via `context.strings.<key>`.
