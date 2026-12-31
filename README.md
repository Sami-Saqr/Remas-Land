# Remas Land

A bilingual (**Arabic default / RTL** & **English / LTR**) mobile e-commerce application for browsing and purchasing Remas Land dairy and gourmet products, built with Flutter for Android and iOS.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20BLoC-blue)

---

## Overview

Remas Land is a customer- and market/wholesale-facing dairy shopping app implemented using a **feature-first Clean Architecture** (`data` / `domain` / `presentation`). It boots offline-first on a local SQLite database via **Drift** (`AppDatabase`), supports optional **Supabase** background catalog sync, reactive **Arabic / English (RTL / LTR)** localization, and full **Light & Dark** theme support.

## Quick Navigation for Developers

- **Feature & Route Map**: [docs/CODE_MAP.md](docs/CODE_MAP.md) — find any screen, BLoC, repository, model, or route in seconds, plus a *"How do I…?"* cookbook.
- **Coding Conventions & Domain Glossary**: [docs/CODING_STYLE.md](docs/CODING_STYLE.md) — naming rules, Arabic ↔ English Domain Glossary, OOP/SOLID & pattern rules, and new-feature checklist.
- **Design Tokens**: [docs/DESIGN_TOKENS.md](docs/DESIGN_TOKENS.md)
- **Architecture & Screens**: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) · [docs/SCREENS.md](docs/SCREENS.md) · [docs/ASSETS.md](docs/ASSETS.md)

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter & Dart (`^3.13.5`) |
| State Management | `flutter_bloc` (`Bloc` & `Cubit`) + `MultiRepositoryProvider` |
| Routing | `go_router` (`StatefulShellRoute.indexedStack` 4-tab shell + root pushed routes) |
| Local Database | `drift` + `sqlite3_flutter_libs` |
| Remote Sync (optional) | `supabase_flutter` |
| Preferences | `shared_preferences` (`PrefsService`) |
| Models & Immutability | `freezed`, `json_annotation`, `equatable` |
| Media & Assets | `flutter_svg`, `cached_network_image`, `image_picker`, WebP assets, bundled `Cairo` & `Poppins` fonts |
| Testing | `flutter_test`, `mocktail` |

## Folder Structure

```text
lib/
├── main.dart                     # App entrypoint (image cache cap, Drift seed, runApp)
├── app/
│   ├── app.dart                  # Root MaterialApp.router, locale/RTL, and theme wiring
│   ├── di/app_dependencies.dart  # MultiRepositoryProvider & MultiBlocProvider DI graph
│   ├── router/app_router.dart    # GoRouter configuration & 4-tab glassy shell scaffold
│   └── theme/                    # AppColors, AppTheme, AppThemeColors, AppTypography, AppSpacing, AppRadii, AppShadows, AppSettingsCubit
├── core/
│   ├── constants/                # AppAssets, AppConstants (routes/timings/defaults), AppStrings (EN/AR)
│   ├── database/                 # Drift AppDatabase, 14 tables/, 5 daos/, and bilingual seed/
│   ├── errors/failures.dart      # Sealed Failure hierarchy & guardDatabaseCall
│   ├── storage/prefs_service.dart# SharedPreferences wrapper
│   ├── supabase/                 # SupabaseConfig, SupabaseSyncService, AppSettingsReader, SupabaseParsing
│   ├── utils/formatters.dart     # Piasters -> EGP currency & bilingual date formatters
│   └── widgets/                  # Shared buttons, cards, badges, bottom nav, state views, AppProductGridCard
└── features/
    ├── account/                  # Profile, Orders, Track Order, Addresses, Favorites, Rewards, Promos, Settings, Notifications, Help, FAQs, Contact, About, Legal, Chatbot
    ├── auth/                     # Splash, Login, Register, Forgot/Reset Password, OTP Verification, Customer/Market account mode
    ├── cart/                     # Cart, Checkout, Saved/Add Visa Cards, Payment OTP/Failed, OrdersBloc
    ├── catalog/                  # Categories, Category Products, Offers, Top Rated, Product Detail, SupabaseProductsService
    ├── home/                     # Consumer & Market Home feeds + modular home widgets
    ├── onboarding/               # First-launch onboarding flow
    ├── search/                   # Debounced bilingual search + filter sheet
    └── wallet/                   # Wallet balance, transactions, and WalletBloc
```

## Getting Started

### Prerequisites

- Flutter SDK (Dart `^3.13.5`)
- Android Studio / Xcode for running on emulator, simulator, or device

### Commands

```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Regenerate Drift / Freezed code after editing tables or entities
dart run build_runner build --delete-conflicting-outputs

# Format & static analysis (must pass with 0 issues)
dart format lib test
flutter analyze

# Run database & unit tests (22 tests)
flutter test test/database/ test/features/catalog/product_size_resolver_test.dart test/features/cart/domain_rules_test.dart
```

### Release Builds

```bash
# Android ARM64 release APK
flutter build apk --release --target-platform android-arm64

# Android App Bundle (Play Store)
flutter build appbundle --release

# iOS release (macOS only)
flutter build ios --release
```

Optional build-time Supabase overrides:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-key
```

## Key Engineering Conventions

1. **Dependencies flow one way**: `presentation -> domain -> data / core`. `core/` must not depend on feature presentation code.
2. **No hardcoded visual tokens**: Colors, text styles, spacing, radii, and shadows come from `lib/app/theme/`; routes and business defaults live in `lib/core/constants/app_constants.dart`.
3. **Zero analyzer issues**: `analysis_options.yaml` enforces strict types (`strict-casts`, `strict-inference`, `strict-raw-types`), `unused_import: error`, `avoid_print`, `unawaited_futures`, `cancel_subscriptions`, and `close_sinks`.
4. **Integer currency**: All monetary amounts are stored and calculated in integer **piasters** (`100 piasters = 1.00 EGP`) and formatted via `AppFormatters`.
