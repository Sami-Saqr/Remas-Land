# Remas Land

A bilingual (English & Arabic) mobile e-commerce application for browsing and purchasing Remas Land dairy and gourmet products, built with Flutter for Android and iOS.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20BLoC-blue)

---

## Overview

Remas Land is a customer-facing dairy and gourmet shopping app designed in Figma and implemented using a feature-first Clean Architecture (`data` / `domain` / `presentation`). It pairs an offline-first local SQLite database (via **Drift**) with background **Supabase** synchronization, reactive **English / Arabic (LTR / RTL)** localization, and full **Light & Dark** theme support.

## Features

- **Bilingual Localization (EN / AR) & RTL Support**
  - Instant reactive language switching between English (LTR) and Arabic (RTL) via `AppStringsScope`, `AppStringsEn`, `AppStringsAr`, and localized `AppFormatters`.
  - Bilingual SQLite schema and seeded data (`*Ar` columns across categories, brands, products, banners, promo codes, and order items) plus bilingual EN/AR search.
  - Locale-aware category grid artwork (`cat_en_1..7` / `cat_ar_1..7`) that switches automatically with the active language.
- **Light & Dark Themes**
  - Complete `AppTheme.light` and `AppTheme.dark` powered by `AppThemeColors` (`ThemeExtension`) and `AppSettingsCubit`, persisted with `shared_preferences`.
  - Custom typography (`Cairo`, `PlusJakartaSans`, `PlayfairDisplay`, `LiberationMono`) and an RTL-aware curved bottom navigation bar (`AppBottomNavBar`).
- **Authentication Flow**
  - Splash screen, Login, Register, Forgot Password, OTP Verification, and Reset Password screens.
- **Home & Discovery**
  - Branded header with address selector, search bar, cover carousel, promotional video player (`video_player`), 3-column category index grid, popular items, new & special offers, deals, brands rail, product rails, and recommended grid.
- **Catalog & Bilingual Search**
  - Categories screen, category-filtered product listing, detailed product screen, and real-time search across English and Arabic titles/descriptions.
- **Cart, Promos & Checkout**
  - Persistent shopping cart with quantity steppers, promo code application, order summary, and checkout flow.
- **Account, Orders & Support**
  - Orders history & order details, saved delivery addresses, favorites, wallet & loyalty rewards, promo codes, settings (language & theme), help center, and in-app chatbot screen.
- **Offline-First Persistence + Supabase Sync**
  - Local SQLite persistence via Drift (`AppDatabase`) with automatic seeding (`DatabaseSeeder`) and non-blocking background sync from Supabase (`SupabaseSyncService`).

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter & Dart (`^3.13.5`) |
| State Management | `flutter_bloc` (`Bloc` & `Cubit`) |
| Navigation | `go_router` |
| Local Database | `drift` + `sqlite3_flutter_libs` |
| Remote Sync | `supabase_flutter` |
| Preferences | `shared_preferences` |
| Models & Immutability | `freezed`, `json_annotation`, `equatable` |
| Media & Vector Assets | `flutter_svg`, `video_player` |
| Testing | `flutter_test`, `mocktail` |
| Design | Figma |

## Project Structure

```text
lib/
├── app/
│   ├── di/                # AppDependencies (repositories, services, BLoCs)
│   ├── router/            # GoRouter configuration & shell navigation
│   ├── theme/             # AppTheme, AppThemeColors, AppTypography, AppSettingsCubit
│   └── app.dart           # Root MaterialApp.router with locale & theme wiring
├── core/
│   ├── constants/         # AppAssets, AppConstants, AppStrings (EN/AR)
│   ├── database/          # Drift AppDatabase, tables, DAOs, and bilingual seeders
│   ├── errors/            # Failure and error handling types
│   ├── storage/           # PrefsService (SharedPreferences wrapper)
│   ├── supabase/          # SupabaseConfig & SupabaseSyncService
│   ├── utils/             # Localized formatters & helpers
│   └── widgets/           # Shared buttons, cards, badges, bottom nav, state views
├── features/
│   ├── account/           # Profile, Orders, Addresses, Favorites, Rewards, Promos, Settings, Help, Chatbot
│   ├── auth/              # Splash, Login, Register, Forgot/Reset Password, OTP Verification
│   ├── cart/              # Shopping cart & Checkout
│   ├── catalog/           # Categories, Category products, Product detail, Supabase product sync
│   ├── home/              # Home screen & modular home sections (carousel, video, rails, grid)
│   ├── search/            # Bilingual product search
│   └── wallet/            # Wallet repository, entity & BLoC
└── main.dart              # App entrypoint (Supabase init, Drift seed, background sync)
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.13.5`)
- Android Studio or VS Code with the Flutter & Dart extensions
- An Android emulator, iOS simulator, or physical device

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/USERNAME/REPO_NAME.git
cd REPO_NAME

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Code Generation & Verification

If you modify Drift tables or Freezed/JSON models, regenerate code with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Run static analysis and tests:

```bash
flutter analyze
flutter test
```

## Building for Release

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS (requires macOS)
flutter build ios --release
```

## Roadmap

- [x] Arabic localization and RTL support
- [x] Light & Dark theme support
- [x] Offline-first Drift database with Supabase sync
- [ ] Online payment gateway integration
- [ ] Live order tracking
- [ ] Push notifications

## Contributing

1. Fork the project
2. Create your feature branch (`git checkout -b feature/your-feature`)
3. Commit your changes (`git commit -m "Add your feature"`)
4. Push to the branch (`git push origin feature/your-feature`)
5. Open a Pull Request

## Author

**Sami**
Mobile Developer
[GitHub](https://github.com/Sami-Saqr) · [LinkedIn](https://www.linkedin.com/in/sami-abdelhallim-8a78b2245/)

## License

This project is proprietary and developed for Remas Land. All rights reserved.
