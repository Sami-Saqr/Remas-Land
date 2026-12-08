# Session Handover

## Current Milestone
Bilingual (Arabic & English) Localization + Dark & Light Theme Support (Complete)

## Done
- **Database & Entities (v2 schema, seed v3)**: Added Arabic columns (`nameAr`, `subtitleAr`, `descriptionAr`, `farmLabelAr`, `unitLabelAr`, `badgeTextAr`, etc.) to `Categories`, `Brands`, `Products`, `Banners`, `PromoCodes`, `OrderItems` with `onUpgrade` migration and regenerated Drift/Freezed files.
- **Seed & Supabase Sync**: Populated full Arabic translations for all 13 products, 9 categories, 7 brands, 5 banners, 2 promos, and seeded order items; updated `CatalogDao.searchProducts` & `CategoryProductsBloc` to search both EN and AR text.
- **Reactive AR/EN Localization**: Replaced static `AppStrings` with `AppStringsScope`, `AppStringsEn`, `AppStringsAr`, `context.strings`/`context.isArabic`, and localized `AppFormatters`.
- **Dark & Light Themes**: Added `AppThemeColors` (`ThemeExtension`), updated `AppTypography` to inherit active `TextTheme`, completed `AppTheme.light` & `AppTheme.dark`, and fixed RTL notch alignment in `AppBottomNavBar`.
- **All Screens & Core Widgets**: Updated Auth, Home, Catalog, Search, Cart, Checkout, Orders, Account, Settings, Rewards, Help, Promos, Addresses, Favorites, Profile, and Chatbot screens to adapt seamlessly to EN/AR (LTR/RTL) and Light/Dark themes.

## In Progress
- None.

## Decisions
- Kept `AppStringsScope` dependency-free without adding external localization packages to `pubspec.yaml`.
- Stored stable internal keys for category filters and payment methods while rendering localized labels in UI.
- Applied light-ink tinting on dark-navy Remas calligraphy PNG logos in dark mode for clear contrast.
