/// Centralized brand and UI copy strings for Remas Land.
///
/// Unifies all in-app copy under [AppStrings] so labels can be updated
/// or localized in one place without hardcoded widget strings.
abstract final class AppStrings {
  // Brand identity
  static const String brandName = 'Remas Land';
  static const String brandShortName = 'REMAS';
  static const String brandPrivilegeLabel = 'PRIVILEGE';
  static const String brandClubSubtitle = 'FARM FRESH CLUB';
  static const String brandCardTitle = 'Remas Card';
  static const String brandCardPromoHeading =
      'Save on Purchases with the\nRemas Card';
  static const String exploreBrandHeading = 'Explore $brandName';
  static const String brandVersionFooter =
      '$brandName Cairo v2.4.1 • Farm Fresh Daily';
  static const String payTitle = 'Remas Pay & Wallet';
  static const String farmPartnerName = 'Remas Farms';
  static const String brandLabName = 'Remas Lab';
  static const String dairyTagline = 'Remas Land Dairy';
  static const String dairyDescriptionBanner =
      '100% pure Egyptian farm-fresh milk, artisanal cheeses & yogurt delivered cold-chain daily.';

  // Auth & onboarding
  static const String welcomeBack = 'Welcome Back';
  static const String greetingSignIn = 'Hello, sign in to continue!';
  static const String orLabel = 'Or';
  static const String orUppercase = 'OR';
  static const String createNewAccount = 'Create new account';
  static const String createAccountHeading = 'Hello! Create Account';
  static const String alreadyHaveAccountPrompt = 'Already have an account? ';
  static const String signInShort = 'Sign in';
  static const String withEmail = 'With Email';
  static const String withPhone = 'With Phone';
  static const String yourNameHint = 'Your name';
  static const String pleaseEnterYourName = 'Please enter your name';
  static const String phoneNumberLabel = 'Phone Number';
  static const String emailAddressLabel = 'Email Address';
  static const String pleaseEnterPhoneNumber = 'Please enter your phone number';
  static const String pleaseEnterEmail = 'Please enter your email';
  static const String passwordMinLengthError =
      'Password must be at least 6 characters';
  static const String signUpButton = 'SIGN UP';
  static const String connectWithFacebook = 'Connect with Facebook';
  static const String connectWithGoogle = 'Connect with Google';
  static const String usernameOrEmail = 'Username or Email';
  static const String pleaseEnterUsernameOrEmail =
      'Please enter username or email';
  static const String password = 'Password';
  static const String pleaseEnterYourPassword = 'Please enter your password';
  static const String signIn = 'SIGN IN';
  static const String forgotPassword = 'Forgot Password?';
  static const String forgotPasswordTitle = 'Forgot Password';
  static const String resetYourPasswordTitle = 'Reset Your Password';
  static const String forgotPasswordInstruction =
      'Enter your email address or phone number and we will send you a verification code.';
  static const String emailOrPhoneHint = 'Email or Phone Number';
  static const String pleaseEnterEmailOrPhone =
      'Please enter your email or phone number';
  static const String sendCodeButton = 'SEND CODE';
  static const String newPasswordTitle = 'New Password';
  static const String createNewPasswordHeading = 'Create New Password';
  static const String createNewPasswordInstruction =
      'Enter and confirm your new password below.';
  static const String newPasswordHint = 'New Password';
  static const String confirmNewPasswordHint = 'Confirm New Password';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String updatePasswordButton = 'UPDATE PASSWORD';
  static const String passwordUpdatedNotice =
      'Password updated! Please sign in with your new password.';
  static const String verificationTitle = 'Verification';
  static const String verifyPhoneTitle = 'Verify Phone Number';
  static const String verifyEmailTitle = 'Verify Email Address';
  static const String enterFourDigitCodeError =
      'Please enter the 4-digit verification code.';
  static const String verifyCodeButton = 'VERIFY CODE';
  static const String resendCodeButton = 'Resend Code';
  static const String defaultSamplePhone = '+20 100 000 0000';
  static const String defaultSampleEmail = 'user@remasland.com';

  // Currency & formatting
  static const String currencyCode = 'EGP';
  static const String shortCurrencySuffix = ' Eg';
  static const String decimalZeroZero = '00';
  static const String placeholderDash = '—';

  // Bottom navigation tabs
  static const String navHome = 'Home';
  static const String navCategory = 'Category';
  static const String navSearch = 'Search';
  static const String navCart = 'Cart';
  static const String navChatbot = 'Chatbot';
  static const String navPay = 'Pay';
  static const String navMore = 'More';
  static const String navSettings = 'Settings';
  static const String navProfile = 'Profile';

  // Common actions & states
  static const String retry = 'Retry';
  static const String viewAll = 'View All';
  static const String seeAll = 'See All';
  static const String clear = 'Clear';
  static const String apply = 'Apply';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String copy = 'Copy';
  static const String requiredField = 'Required';
  static const String loadingMessage = 'Loading fresh dairy...';
  static const String genericErrorTitle = 'Something went wrong';
  static const String genericErrorMessage =
      'We could not load this content right now. Please try again.';
  static const String emptyListTitle = 'Nothing here yet';
  static const String emptyListMessage =
      'Check back soon or adjust your filters.';

  // Home & Discovery
  static const String deliverToLabel = 'DELIVER TO';
  static const String addDestination = 'Add destination';
  static const String discoverNewProductsTitle = 'Discover Our New Products';
  static const String discoverTagline =
      'We are here with the best Cheese in town.';
  static const String buyNow = 'Buy Now';
  static const String popularTitle = 'Popular ';
  static const String popularItemsSuffix = 'ITEMS';
  static const String popularItemsTitle = 'Popular Items';
  static const String newFromStoreTitle = 'New From Remas Store';
  static const String newOffersTitle = 'New Offers';
  static const String topRatedItemsTitle = 'Top Rated Items';
  static const String recommendedForYouTitle = 'Recommended For You';
  static const String aislesOverline = 'AISLES & LARDER';
  static const String spotlightTitle = 'The Spotlight';
  static const String specialOffersTitle = 'Special Offers';
  static const String topPartnersOverline = 'TOP QUALITY PARTNERS';
  static const String shopByBrandsTitle = 'Shop by Brands';
  static const String curatedOverline = 'CURATED EXPERIENCES';
  static const String shopDealsTitle = 'Shop Deals & More';
  static const String shopDealsSubtitle =
      'Exclusive packages & seasonal treats';
  static const String catalogueOverline = 'CATALOGUE INDEX';
  static const String shopByCategoryTitle = 'Shop by Category';
  static const String shopByCategorySubtitle = 'Browse all fresh dairy aisles';
  static const String categoriesTitleAr = 'الاقسام';
  static const String viewMoreAr = 'عرض المزيد';
  static const String exploreAll = 'Explore All';
  static const String mostSoldTitle = 'Most Sold';
  static const String startingLabel = 'Starting';
  static const String zMixBannerTitle = 'The All New Z-mix';
  static const String zMixBannerSubtitle = 'With 3 different Flavors';

  // Search & Category
  static const String searchPlaceholder = 'Search milk, cheese, desserts...';
  static const List<String> searchAnimatedHints = [
    'Search for cheese',
    'Search for milk',
    'Search for yogurt',
    'Search for butter',
    'Search for desserts',
  ];
  static const String searchInCategoryPlaceholder =
      'Search in this category...';
  static const String popularSearchesOverline = 'POPULAR SEARCHES';
  static const List<String> popularSearchTags = [
    'Milk',
    'Cheese',
    'Yogurt',
    'Butter',
    'Qashtouta',
    'Honey',
  ];
  static const String allProductsTitle = 'All Products';
  static const String productsTitle = 'Products';
  static const String filterAll = 'All';
  static const String filterOnSale = 'On Sale';
  static const String filterPopular = 'Popular';
  static const String trendingLabel = 'Trending';
  static const String matchingProductsTitle = 'Matching Products';
  static const String filterLabel = 'Filter';

  // Product Detail
  static const String productDetailsTitle = 'Product Details';
  static const String productNotFoundTitle = 'Product not found';
  static const String productNotFoundMessage =
      'This product may have been removed.';
  static const String descriptionLabel = 'Description';
  static const String selectWeightLabel = 'Select Weight';
  static const String quantityCountLabel = 'Quantity (Count)';
  static const String frequentlyBoughtTogether = 'Frequently Bought Together';

  // Cart & Checkout
  static const String myCartTitle = 'My Cart';
  static const String morningDeliveryActive = 'MORNING DELIVERY ACTIVE';
  static const String emptyCartTitle = 'No Products Added Yet';
  static const String emptyCartMessage =
      "Looks like you haven't added anything to your cart. Explore our fresh morning milk, artisanal cheese, and sweet Egyptian Qashtouta.";
  static const String exploreProductsCta = 'Explore Products';
  static const String trendingCategoriesTitle = 'Trending Categories';
  static const String freshFromFarms = 'Fresh from Farms';
  static const String goesGreatWithTitle = 'Goes Great With';
  static const String pairAndSave = 'PAIR & SAVE';
  static const String orderSummaryTitle = 'Order Summary';
  static const String subtotalLabel = 'Subtotal';
  static const String deliveryFeeLabel = 'Delivery Fee';
  static const String coldPackagingLabel = 'Cold Packaging';
  static const String totalLabel = 'Total';
  static const String discountLabel = 'Discount';
  static const String serviceFeeLabel = 'Service fee';
  static const String goToCheckout = 'Go to Checkout';
  static const String coldChainGuarantee =
      'Guaranteed Cold Chain & Fresh Delivery';
  static const String orderNoteTitle = 'Note for Delivery / Order';
  static const String orderNoteOptional = 'Optional';
  static const String orderNoteHint =
      'Add a note for the driver or any special request (e.g. call on arrival, leave at door)...';
  static const String checkoutTitle = 'Checkout';
  static const String emptyCartCheckoutTitle = 'Your cart is empty';
  static const String emptyCartCheckoutMessage =
      'Add fresh dairy items before checking out.';
  static const String defaultAddressFallback = 'Zamalek, Cairo';
  static const String deliveryAddressOverline = 'DELIVERY ADDRESS';
  static const String deliveryAddressTitle = 'Delivery Address';
  static const String paymentMethodTitle = 'Payment Method';
  static const String paymentCashOnDelivery = 'Cash on Delivery';
  static const String paymentCreditDebitCard = 'Credit / Debit Card';
  static const String paymentRemasWallet = 'Remas Wallet';
  static const String placingOrderLabel = 'Placing Order...';
  static const String orderPlacedSuccess = 'Order placed successfully!';
  static const String orderFailedMessage = 'Order failed';

  // Wallet & Pay
  static const String encryptedLabel = 'ENCRYPTED';
  static const String yourBalanceLabel = 'YOUR BALANCE';
  static const String addToBalance = 'Add to Balance';
  static const String savedCards = 'Saved Cards';
  static const String quickPayTitle = 'Quick Pay & Top-up';
  static const String recentTransactionsTitle = 'Recent Transactions';

  // Account, Orders, Addresses, Settings, Help & Chatbot
  static const String exploreSectionHeader = 'EXPLORE';
  static const String accountCareSectionHeader = 'ACCOUNT & CARE';
  static const String logOut = 'Log Out';
  static const String logOutUppercase = 'LOG OUT';
  static const String pressBackAgainToExit = 'Press back again to exit';
  static const String myOrdersTitle = 'My Orders';
  static const String orderDetailsTitle = 'Order Details';
  static const String noOrdersTitle = 'No orders yet';
  static const String noOrdersMessage =
      'Your recently placed orders will appear here.';
  static const String startShoppingCta = 'Start Shopping';
  static const String noMatchingOrdersTitle = 'No matching orders';
  static const String tryAnotherFilterMessage =
      'Try switching to another filter.';
  static const String showAllCta = 'Show All';
  static const String orderAgain = 'Order again';
  static const String getHelp = 'Get help';
  static const String viewDetails = 'View details';
  static const String rateLabel = 'Rate';
  static const String statusDelivered = 'Delivered';
  static const String statusOnTheWay = 'On the way';
  static const String statusPreparing = 'Preparing';
  static const String statusCancelled = 'Cancelled';
  static const String deliveryAddressesTitle = 'Delivery Addresses';
  static const String addDestinationButton = 'Add Destination';
  static const String addDestinationDialogTitle = 'Add Delivery Destination';
  static const String noDestinationTitle = 'No destination added';
  static const String noDestinationMessage =
      'Add your delivery destination to see it on Home.';
  static const String defaultBadgeLabel = 'DEFAULT';
  static const String favoritesTitle = 'Favorites & Saved Lists';
  static const String noFavoritesTitle = 'No favorites yet';
  static const String noFavoritesMessage =
      'Tap the heart icon on any product to save it here for quick access.';
  static const String browseProductsCta = 'Browse Products';
  static const String promosTitle = 'Promo Codes & Vouchers';
  static const String noPromosTitle = 'No promo codes right now';
  static const String noPromosMessage =
      'Check back soon for fresh Remas Land offers.';
  static const String rewardsTitle = 'Rewards';
  static const String availableRewardsTitle = 'Available Rewards';
  static const String claimedLabel = 'Claimed';
  static const String redeemLabel = 'Redeem';
  static const String settingsTitle = 'Settings & Preferences';
  static const String chooseProfilePictureTitle = 'Choose Profile Picture';
  static const String profilePictureTitle = 'Profile Picture';
  static const String tapToChangeAvatarSubtitle = 'Tap to change avatar';
  static const String usernameTitle = 'Username';
  static const String changeUsernameTitle = 'Change Username';
  static const String fullNameLabel = 'Full Name';
  static const String usernameUpdatedNotice = 'Username updated';
  static const String changePhoneNumberTitle = 'Change Phone Number';
  static const String newPhoneNumberLabel = 'New Phone Number';
  static const String sendOtpButton = 'Send OTP';
  static const String darkThemeTitle = 'Dark Theme';
  static const String darkModeActive = 'Dark mode active';
  static const String lightModeActive = 'Light mode active';
  static const String languageTitle = 'Language';
  static const String languageArabicLabel = 'العربية (AR)';
  static const String languageEnglishLabel = 'English (EN)';
  static const String languageCodeEn = 'en';
  static const String languageCodeAr = 'ar';
  static const String languageLabelEn = 'EN';
  static const String languageLabelAr = 'AR';
  static const String guestDisplayName = 'Remas Guest';
  static const String goldMemberTier = 'Gold Member';
  static const String inviteAFriendTitle = 'Invite a Friend';
  static const String chatWithUsTitle = 'Chat with Us';
  static const String helpAndFaqsTitle = 'Help & FAQs';
  static const String faqHeading = 'Frequently Asked Questions';
  static const String chatbotTitle = 'Remas Chatbot';
  static const String chatbotHint = 'Ask Remas Assistant...';
  static const String morningMilkingPassTitle = 'Morning Milking Pass';
  static const String morningMilkingPassSubtitle =
      'Guaranteed delivery before 7:00 AM';
  static const String activeBadgeLabel = 'Active';
  static const String ordersBentoTitle = 'Orders';
  static const String ordersBentoSubtitle = 'Track & reorder fast';
  static const String rewardsBentoTitle = 'Rewards';
  static const String rewardsBentoSubtitle = 'Free desserts ready';
}
