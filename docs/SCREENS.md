# Screens Specification — Remas Land

All primary browse screens share the **4-tab floating glassy bottom navigation bar** (`Home`, `Search`, `Cart` with live item count badge, `More`) and the floating **Remo AI** assistant button (`RemoFloatingButton`). Deeper pushed routes hide the bottom bar.

For the exact file-to-route mapping (`Screen | BLoC | Repository | Models | Route`), see [CODE_MAP.md](CODE_MAP.md).

---

## 1. Auth & Onboarding Flow (Full Screen)
- **Splash (`/splash`)**: Animated brand splash navigating to Onboarding, Login, or Home.
- **Onboarding (`/onboarding`)**: First-launch intro slides.
- **Login (`/login`) & Register (`/register`)**: Mail/Phone login tabs, **Customer** vs. **Market (Wholesale)** account mode selector (`AuthCubit`), and registration form.
- **Recovery (`/forgot-password`, `/verify-otp`, `/reset-password`)**: Channel-specific password recovery with 6-digit OTP verification.

## 2. Shell Tabs (4-Tab Floating Glassy Shell)
1. **Home (`/home`, Tab 0)**:
   - Renders Consumer Home (`HomeScreen`) or Market/Wholesale Home (`MarketHomeFeedBody`) based on `AuthCubit.state.isMarket`.
   - Nested shell routes keeping the bottom bar visible: **Offers (`/offers`)**, **Top Rated (`/top-rated`)**, **Categories (`/categories`)**, and **Category Products (`/category/:slug`)**.
2. **Search (`/search`, Tab 1)**:
   - Rounded search bar with clear & filter buttons (`SearchInputBarWidget`), recent history + illustration (`SearchHistoryEmptyViewWidget`), quick category chips, filter/sort bottom sheet (`SearchFilterSheet` + `ProductSearchFilter`), and 2-column `AppProductGridCard` grid.
3. **Cart (`/cart`, Tab 2)**:
   - Switches reactively between **Empty Cart (`CartEmptyViewWidget`)** and **Filled Cart (`CartFilledViewWidget`)** with COD/Visa selector, item cards, promo code input, order summary, and delivery instructions.
4. **More & Account (`/more`, Tab 3)**:
   - Profile summary card, quick links to Orders (nested at `/orders`), Addresses, Favorites, Rewards, Promos, Notifications, Settings, Help/FAQs, Contact Us, About Us, Legal Documents, and Log Out sheet.

## 3. Full-Screen Pushed Routes (Bottom Bar Hidden)
- **Product Detail (`/product/:id`)**: Hero photo, localized description, price + quantity stepper, variant/size chips (`resolveDefaultProductSizes`), nutrition & storage facts (`ProductFactsCardWidget`), recommended list (`ProductRecommendedListWidget`), and sticky favorite + Add to Cart bottom bar.
- **Checkout & Payment (`/checkout`, plus pushed `AvailableCardsScreen`, `AddCardScreen`, `PaymentOtpScreen`, `PaymentFailedScreen`)**: Order summary, payment method card, shipping address card, and Submit Order CTA dispatching `OrderPlaced` to `OrdersBloc`.
- **Order Details & Track Order (pushed from `/orders`)**: Itemized order details, 1-tap Reorder, and 4-stage delivery timeline (`OrderStatus.trackingStepIndex`) with courier info.
- **Account Sub-Pages**:
  - **Edit Profile (`/account/profile`)**: Avatar camera/gallery picker (`ProfilePhotoSourceSheet`), name, phone, email, `UserGender` selector, date of birth, and Change Password (`/account/change-password`).
  - **Delivery Addresses (`/addresses`)**: Saved addresses list, add/edit address, and Cairo location map picker.
  - **Notifications (`/notifications`)**: Persistent read/unread state (`PrefsService`), mark-all toggle, and tap-to-read detail sheet.
  - **Settings (`/account/settings`)**: Notification toggle, Arabic/English language bottom sheet (`AppSettingsCubit`), and Delete Account confirmation sheet.
  - **Rewards (`/account/rewards`), Favorites (`/account/favorites`), Promos (`/account/promos`)**: Wallet/loyalty overview, favorited products grid, and one-tap promo codes.
  - **Support & Info**: Help (`/account/help`), FAQs (`/account/faqs`), Contact Us (`/account/contact-us`), About Us (`/account/about-us`), Terms (`/account/terms`), Privacy (`/account/privacy`), and Remo AI Chatbot (`/chatbot` / `/account/chat`).
