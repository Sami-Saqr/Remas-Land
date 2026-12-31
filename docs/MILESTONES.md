# Milestones — Remas Land

- [x] **M0 — Setup & Docs**: Audit Figma, create Flutter project (`remas_land`), configure dependencies & strict `analysis_options.yaml`, create Clean Architecture folder skeleton, and write project docs.
- [x] **M1 — Theme, Design Tokens, Shared UI Kit & App Shell**: Implement `lib/app/theme/` tokens (Light & Dark), shared `core/widgets/`, and `go_router` shell.
- [x] **M2 — Local Database (Drift) & Seed Data**: Define 16 Drift tables, 5 DAOs, idempotent startup seeder, and `PrefsService`.
- [x] **M3 — Feature: Home (Consumer & Market)**: Implement Consumer Home (`HomeScreen`) and Market/Wholesale Home (`MarketHomeFeedBody`) with cover carousel, 3-column category photo grid with hover/press calligraphy crossfade, popular items, new offers, product rails, and recommended grid.
- [x] **M4 — Feature: Catalog & Product Detail**: Implement Categories screen, Category Products, Offers, Top Rated, and Product Detail with size/variant selector, nutrition facts, favorites, and recommended pairings.
- [x] **M5 — Feature: Bilingual Search**: Implement debounced (300ms) bilingual EN/AR search, search history, quick category chips, and filter/sort bottom sheet.
- [x] **M6 — Feature: Cart, Checkout & Payment Flows**: Implement Empty/Filled Cart, COD & Visa payment flows (`AvailableCardsScreen`, `AddCardScreen`, `PaymentOtpScreen`, `PaymentFailedScreen`), Checkout confirmation, and local order creation.
- [x] **M7 — Feature: Wallet & Rewards**: Implement local EGP wallet, transactions, privilege card, and rewards screen backed by `WalletBloc`.
- [x] **M8 — Feature: Account, Orders, Auth & Support**: Implement Auth/Onboarding (`Customer`/`Market` mode, OTP, password recovery), Profile (with camera/gallery photo picker), Orders & Track Order timeline, Addresses & Map picker, Favorites, Promos, Notifications (read/unread persistence + detail sheet), Settings (AR/EN language switcher), Help/FAQs, Contact Us, About Us, Legal Docs, and Remo AI Chatbot.
- [x] **M9 — Localization (Arabic Default / RTL), Performance & APK Optimization**: Default app to Arabic (RTL) with bundled `Cairo` + `Poppins` fonts; optimize images to WebP and tune runtime perf, reducing release ARM64 APK from **138.6 MB → ~24.5 MB (−82.3%)**.
- [x] **M10 — Code-Quality & Supplemental Architecture/OOP/SOLID/Naming Refactor**:
  - Removed 9 dead files, replaced all `debugPrint` & empty `catch` blocks with `dart:developer` `log`, eliminated all 21 hardcoded `Color(0x...)` outside `lib/app/theme/`, split all 11 oversized screens/widgets, extracted shared `AppProductGridCard` & `OrderSummaryRowWidget`.
  - Introduced domain enums (`OrderStatus`, `PromoDiscountType`, `UserGender`), `DiscountStrategy`, `ProductSearchFilter`, `OrderNumberGenerator`, fixed DIP in `HomeBloc`, added unit tests (`22/22` DB + unit tests passing, `flutter analyze` = 0 issues), and created `docs/CODE_MAP.md` & `docs/CODING_STYLE.md`.
