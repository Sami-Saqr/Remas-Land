`# Architecture — Remas Land

## Folder Layout
```text
lib/
├── main.dart                     # Entrypoint: image cache cap (50 MB), Drift seed, runApp
├── app/
│   ├── app.dart                  # Root MaterialApp.router, Light/Dark theme, AR/EN RTL wiring
│   ├── di/app_dependencies.dart  # MultiRepositoryProvider & MultiBlocProvider composition root
│   ├── router/app_router.dart    # GoRouter config + 4-tab floating glassy shell + Remo AI button
│   └── theme/                    # AppColors, AppTheme, AppThemeColors, AppTypography, AppSpacing, AppRadii, AppShadows, AppSettingsCubit
├── core/
│   ├── constants/                # AppAssets, AppConstants (routes/timings/defaults), AppStrings (EN/AR)
│   ├── database/                 # Drift AppDatabase (schemaVersion = 4), tables/, daos/, seed/
│   ├── errors/failures.dart      # Sealed Failure hierarchy + guardDatabaseCall
│   ├── storage/prefs_service.dart# SharedPreferences wrapper for settings, auth, & read flags
│   ├── supabase/                 # SupabaseConfig, SupabaseSyncService, AppSettingsReader, SupabaseParsing
│   ├── utils/formatters.dart     # Integer piasters -> EGP currency & bilingual date formatters
│   └── widgets/                  # Shared UI kit (buttons, cards, badges, bottom nav, AppProductGridCard, state views)
└── features/
    ├── account/                  # data / domain (UserGender) / presentation (bloc, screens, widgets)
    ├── auth/                     # presentation (AuthCubit, Customer/Market mode, screens, widgets)
    ├── cart/                     # data (OrderNumberGenerator) / domain (OrderStatus, PromoDiscountType) / presentation (CartBloc, OrdersBloc, screens, widgets)
    ├── catalog/                  # data (SupabaseProductsService) / domain / presentation (CatalogBloc, ProductDetailBloc, screens, widgets)
    ├── home/                     # data / domain / presentation (HomeBloc, Consumer & Market screens, widgets)
    ├── onboarding/               # presentation (OnboardingScreen)
    ├── search/                   # data / domain (ProductSearchFilter) / presentation (SearchBloc, screens, widgets)
    └── wallet/                   # data / domain / presentation (WalletBloc)
```

## Layer Rules (Feature-First Clean Architecture)
- **Domain**: Pure Dart immutable entities (`@freezed`), repository interfaces, domain enums (`OrderStatus`, `PromoDiscountType`, `UserGender`), and pure strategies/policies (`DiscountStrategy`, `ProductSearchFilter`). Zero Flutter/Drift imports.
- **Data**: Drift DAOs, mappers (`CatalogMapper`, `CartMapper`), `OrderNumberGenerator`, optional Supabase sync services, and `*RepositoryImpl` classes.
- **Presentation**: `flutter_bloc` (`Bloc` & `Cubit`) and UI screens/widgets. Presentation depends only on domain abstractions (never concrete `*RepositoryImpl` or Drift directly).
- **One-way dependencies**: `presentation -> domain -> data / core`. `core/` must not depend on feature presentation code.

## State Management (`flutter_bloc`)
- Global repositories and BLoCs/Cubits are wired once in `lib/app/di/app_dependencies.dart` via `MultiRepositoryProvider` and `MultiBlocProvider`:
  - Global: `AppSettingsCubit`, `AuthCubit`, `HomeBloc`, `CatalogBloc`, `CartBloc`, `OrdersBloc`, `AccountBloc`, `WalletBloc`.
  - Screen-scoped: `ProductDetailBloc`, `CategoryProductsBloc`, `SearchBloc` (with 300ms debounce).
- Every async/list screen renders explicit **loading**, **empty**, **error**, and **success** states via `AppLoadingView`, `AppEmptyView`, and `AppErrorView`.

## Routing (`go_router`)
- `StatefulShellRoute.indexedStack` hosts the **4 persistent bottom tabs** with a floating glassy bottom nav bar and floating Remo AI button:
  1. `/home` — Home (Consumer or Market/Wholesale layout, plus nested `/offers`, `/top-rated`, `/categories`, `/category/:slug`)
  2. `/search` — Search
  3. `/cart` — Cart (switches reactively between Empty Cart & Filled Cart)
  4. `/more` — More & Account (plus nested `/orders`)
- Full-screen root pushed routes (bottom bar hidden): `/splash`, `/onboarding`, `/login`, `/register`, `/forgot-password`, `/verify-otp`, `/reset-password`, `/product/:id`, `/checkout`, `/account/profile`, `/addresses`, `/account/rewards`, `/account/favorites`, `/account/promos`, `/account/settings`, `/account/help`, `/chatbot`, `/notifications`, `/account/contact-us`, `/account/about-us`, `/account/faqs`, `/account/terms`, `/account/privacy`, `/account/change-password`.

## Local Database (`drift`) & Optional Sync
- Single local SQLite database (`remas_land.sqlite`, `schemaVersion = 4`) initialized via `path_provider` + `sqlite3_flutter_libs`, with `PRAGMA foreign_keys = ON` and explicit `MigrationStrategy(onCreate, onUpgrade)`.
- **Monetary Representation**: All monetary columns and domain math use integer **piasters** (`100 piasters = 1.00 EGP`) and format via `AppFormatters`.
- **Tables (`core/database/tables/`)**: `Categories`, `Brands`, `Products`, `ProductVariants`, `Banners`, `CartItems`, `Favorites`, `Addresses`, `Orders`, `OrderItems`, `WalletAccounts`, `WalletTransactions`, `SavedCards`, `PromoCodes`, `UserProfiles`, `AppSettings`.
- **DAOs (`core/database/daos/`)**: `CatalogDao`, `CartDao`, `OrdersDao`, `WalletDao`, `AccountDao`.
- **Idempotent Seeding (`core/database/seed/`)**: `DatabaseSeeder.seedIfNeeded()` runs on first launch and version upgrades (`currentSeedVersion = 7`), tracked via `PrefsService`.
- **Optional Supabase Sync (`core/supabase/`)**: `SupabaseSyncService` and `SupabaseProductsService` support merging remote catalog/banners/promos/settings into the local Drift cache; `main.dart` currently boots in offline-first SQLite mode.
