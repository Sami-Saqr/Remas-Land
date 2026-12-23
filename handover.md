# Session Handover

## Current Milestone
Full Figma Redesign (All 35 Screens) — Complete

## Done
- **Glassy Shell & Navigation (`app_bottom_nav_bar.dart`, `remo_floating_button.dart`, `app_brand_header.dart`, `app_router.dart`)**: Replaced 5-tab curved bar with 4-tab frosted-glass floating pill navbar (`Home`, `Search`, `Cart`, `Profile`) that smoothly slides down/hides on scroll down and reappears on scroll up; added `RemoFloatingButton` (tap opens Remo AI, hold reveals `"Ask Remo!"` speech bubble); added shared `AppBrandHeader`.
- **Home, Offers & Top Rated**: Updated Home header, search bar, alternating asymmetric pink/blue `New Offers` bundle cards (`home_new_offers_widget.dart`), Top Rated rail cards, and Recommended rows; added `OffersScreen` (`/offers`) and `TopRatedScreen` (`/top-rated`).
- **Search & Filter**: Updated `SearchScreen` with History + empty illustration (`search_empty_illustration.png`), quick category chips + 2-column results grid, and `SearchFilterSheet` (category, price range, sort, live result count).
- **Location & Addresses**: Updated `AddressesScreen` with saved address cards + default badges, added `ChooseLocationMapScreen` (`cairo_map_preview.png`), and `AddAddressScreen`.
- **Cart & Payment Flow**: Updated `CartScreen` (`CartEmptyViewWidget` with `cart_empty_illustration.png` + `CartFilledViewWidget` with Cash/Visa selector, promo input, summary, instructions); added `DeliveryDateScreen`, `AvailableCardsScreen`, `AddCardScreen` (live card preview + 16-digit/3-digit validation error state), `PaymentOtpScreen`, `PaymentFailedScreen`, and updated `CheckoutScreen` (Submit Order).
- **Orders, Profile, Settings, Info, Remo AI & Notifications**: Updated `OrdersScreen`, `OrderDetailsScreen`, `MoreScreen` (+ Logout sheet), `FavoritesScreen` (grid + empty), `SettingsScreen` (+ Language & Delete Account sheets), `ChatbotScreen` (Ask Remo), and added `TrackOrderScreen`, `ContactUsScreen`, `AboutUsScreen`, `FaqsScreen`, and `NotificationsScreen` (filled + `notification_empty_illustration.png` empty state).

## In Progress
- None.

## Decisions
- All downloaded Figma illustrations (`search_empty_illustration.png`, `cart_empty_illustration.png`, `cairo_map_preview.png`, `notification_empty_illustration.png`) are stored locally in `assets/images/` and registered in `AppAssets`.
- Supabase startup initialization and sync are currently disabled; the app runs 100% offline from local SQLite (`DatabaseSeeder.ensureOfflineLocalDataActive()`).
- `HomeScreen` uses a `Column` with `AppBrandHeader` + `ListView` instead of `SliverPersistentHeader` to avoid `SliverGeometry` layoutExtent crashes.
