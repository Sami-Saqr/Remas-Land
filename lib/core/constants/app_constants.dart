/// Application-wide non-string constants, routes, timings, and business defaults.
abstract final class AppConstants {
  // Route paths
  static const String routeSplash = '/splash';
  static const String routeOnboarding = '/onboarding';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeMarketBusinessType = '/register/market-type';
  static const String routeForgotPassword = '/forgot-password';
  static const String routeVerifyOtp = '/verify-otp';
  static const String routeResetPassword = '/reset-password';
  static const String routeHome = '/home';
  static const String routeCategories = '/categories';
  static const String routeSearch = '/search';
  static const String routeCart = '/cart';
  static const String routeChatbot = '/chatbot';
  static const String routePay = '/pay';
  static const String routeMore = '/more';
  static const String routeOffers = '/offers';
  static const String routeTopRated = '/top-rated';
  static const String routeNotifications = '/notifications';
  static const String routeOrderDetails = '/order-details';
  static const String routeTrackOrder = '/track-order';
  static const String routeContactUs = '/account/contact-us';
  static const String routeAboutUs = '/account/about-us';
  static const String routeFaqs = '/account/faqs';
  static const String routeTerms = '/account/terms';
  static const String routePrivacy = '/account/privacy';
  static const String routeChangePassword = '/account/change-password';
  static const String routeAddCard = '/checkout/add-card';
  static const String routeCategory = '/category/:slug';
  static const String routeProduct = '/product/:id';
  static const String routeCheckout = '/checkout';
  static const String routeOrders = '/orders';
  static const String routeAddresses = '/addresses';
  static const String routeRewards = '/account/rewards';
  static const String routeFavorites = '/account/favorites';
  static const String routePromos = '/account/promos';
  static const String routeSettings = '/account/settings';
  static const String routeHelp = '/account/help';
  static const String routeChat = '/account/chat';
  static const String routeProfile = '/account/profile';

  static const String categorySlugAll = 'all';
  static const String categorySlugOffers = 'offers';
  static String categoryPath(String slug) => '/category/$slug';
  static String productPath(String id) => '/product/$id';

  // Durations & animations
  static const Duration splashAnimationDuration = Duration(milliseconds: 1000);
  static const Duration splashNavigationDelay = Duration(milliseconds: 2300);
  static const Duration bannerAutoSlideDuration = Duration(seconds: 3);
  static const Duration bannerTransitionDuration = Duration(milliseconds: 420);
  static const Duration coverCarouselTransitionDuration = Duration(
    milliseconds: 650,
  );
  static const Duration indicatorAnimationDuration = Duration(
    milliseconds: 280,
  );
  static const Duration chipAnimationDuration = Duration(milliseconds: 180);
  static const Duration snackbarShortDuration = Duration(seconds: 1);
  static const Duration exitPromptDuration = Duration(seconds: 2);

  // Form & pagination limits
  static const int minPasswordLength = 6;
  static const int resetPasswordMinLength = 8;
  static const int otpDigitCount = 6;
  static const int otpResendSeconds = 59;
  static const int maxOrderNoteLength = 200;
  static const int recentOrderDetailsLimit = 3;
  static const int maxRatingStars = 5;
  static const int specialOffersCountdownSeconds = 8 * 60 + 34;

  // Order & fee defaults in integer piasters (100 piasters = 1.00 EGP)
  static const int piastersPerEgp = 100;
  static const int standardDeliveryFeePiasters = 2500;
  static const int coldPackagingFeePiasters = 1000;

  // Local database
  static const String databaseFileName = 'remas_land.sqlite';
  static const int currentSeedVersion = 10;

  // Demo flags
  // TODO(release): Set seedDemoCart to false before release and clear seeded cart items — tracked in pre-release checklist.
  static const bool seedDemoCart = true;
}
