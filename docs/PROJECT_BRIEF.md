# Project Brief — Remas Land

## Purpose
**Remas Land** (`ريماس لاند`) is a bilingual (**Arabic default / RTL** & **English / LTR**), Light & Dark theme mobile e-commerce app (Android + iOS) for fresh artisanal Egyptian dairy, farm products, desserts, and wholesale market orders. It runs offline-first on a local SQLite database (**Drift**) with optional **Supabase** background catalog sync.

## Core User Flows
1. **Onboarding & Authentication (`Auth`)**: Splash screen, first-launch onboarding, Login/Register with **Customer** vs. **Market (Wholesale)** account mode selection, Forgot Password, 6-digit OTP verification, and Reset Password.
2. **Browse Home (`Home`)**:
   - **Consumer Home**: Branded header, search bar, auto-sliding cover carousel, 3-column category photo grid (crossfading to localized Arabic/English calligraphy labels on hover/press), Popular Items, New Offers, Top Rated rail, and Recommended grid.
   - **Market Home**: Wholesale-focused layout with bulk product grid and limited-offer categories.
3. **Catalog & Product Details (`Catalog`)**: Browse Categories, Offers, and Top Rated; open Product Detail to pick variants/sizes, inspect nutrition/storage facts, toggle favorites, and add to cart.
4. **Search & Filter (`Search`)**: Real-time debounced (300ms) bilingual Arabic/English search with search history, quick category chips, and filter/sort bottom sheet (category, EGP price range, sort by popular/price/newest).
5. **Cart, Promos & Checkout (`Cart`)**: Reactive Empty/Filled cart, COD vs. Visa selection, quantity steppers, promo codes, saved/new Visa card screens, OTP/failed payment states, and Checkout confirmation creating a persistent local order with a unique 12-digit numeric order number.
6. **Account, Orders & Support (`More`)**: Edit Profile (with camera/gallery avatar picker), Orders history & 4-stage Track Order timeline, Delivery Addresses CRUD & Cairo map picker, Favorites, Rewards/Wallet, Promos, Notifications (mark-all & tap-to-read detail sheet), Settings (Arabic/English switcher), Help/FAQs, Contact Us, About Us, Legal Documents, and floating **Remo AI** assistant button.
