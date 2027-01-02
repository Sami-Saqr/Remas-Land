import 'package:flutter/widgets.dart';

import 'package:remas_land/core/constants/app_strings_ar.dart';
import 'package:remas_land/core/constants/app_strings_en.dart';

export 'app_strings_ar.dart';
export 'app_strings_en.dart';

/// Cover carousel card specification.
class LocalizedCoverCard {
  const LocalizedCoverCard({
    required this.headline,
    required this.subline1,
    required this.subline2,
    required this.priceLabel,
    required this.priceValue,
  });

  final String headline;
  final String subline1;
  final String subline2;
  final String priceLabel;
  final String priceValue;
}

/// FAQ entry model.
class LocalizedFaqItem {
  const LocalizedFaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// Reward entry model.
class LocalizedRewardItem {
  const LocalizedRewardItem({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
  });

  final String id;
  final String title;
  final String description;
  final int points;
}

/// Inherited scope providing reactive [AppStrings] down the widget tree.
class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    required this.locale,
    required super.child,
    super.key,
  });

  final Locale locale;

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      oldWidget.locale.languageCode != locale.languageCode;
}

/// Ergonomic localization accessors on [BuildContext].
extension AppStringsContextX on BuildContext {
  AppStrings get strings => AppStrings.of(this);
  bool get isArabic => AppStrings.localeOf(this).languageCode == 'ar';
}

/// Abstract localization contract implemented by [AppStringsEn] and [AppStringsAr].
abstract class AppStrings {
  const AppStrings();

  static const AppStringsEn en = AppStringsEn();
  static const AppStringsAr ar = AppStringsAr();

  // Static language-invariant constants & seed helpers
  static const String brandNameEn = 'Remas Land';
  static const String brandNameAr = 'ريماس لاند';
  static const String brandLabNameEn = 'Remas Lab';
  static const String brandLabNameAr = 'معمل ريماس';
  static const String languageArabicLabel = 'العربية (AR)';
  static const String languageEnglishLabel = 'English (EN)';
  static const String languageCodeEn = 'en';
  static const String languageCodeAr = 'ar';
  static const String languageLabelEn = 'EN';
  static const String languageLabelAr = 'AR';
  static const String placeholderDash = '—';
  static const String decimalZeroZero = '00';
  static const String defaultSamplePhone = '+20 100 000 0000';
  static const String defaultSampleEmail = 'user@remasland.com';

  /// Returns the active [Locale] from [AppStringsScope] or Flutter [Localizations].
  static Locale localeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    if (scope != null) return scope.locale;
    return Localizations.maybeLocaleOf(context) ?? const Locale('ar');
  }

  /// Returns localized [AppStrings] for the active [BuildContext] and subscribes to locale changes.
  static AppStrings of(BuildContext context) =>
      forLanguageCode(localeOf(context).languageCode);

  static AppStrings forLanguageCode(String code) => code == 'en' ? en : ar;

  // Brand identity
  String get brandName;
  String get brandShortName;
  String get brandPrivilegeLabel;
  String get brandClubSubtitle;
  String get brandCardTitle;
  String get brandCardPromoHeading;
  String get exploreBrandHeading;
  String get brandVersionFooter;
  String get payTitle;
  String get farmPartnerName;
  String get brandLabName;
  String get dairyTagline;
  String get dairyDescriptionBanner;

  // Auth & onboarding
  String get welcomeBack;
  String get greetingSignIn;
  String get orLabel;
  String get orUppercase;
  String get createNewAccount;
  String get createAccountHeading;
  String get alreadyHaveAccountPrompt;
  String get signInShort;
  String get withEmail;
  String get withPhone;
  String get yourNameHint;
  String get pleaseEnterYourName;
  String get phoneNumberLabel;
  String get emailAddressLabel;
  String get pleaseEnterPhoneNumber;
  String get pleaseEnterEmail;
  String get passwordMinLengthError;
  String get signUpButton;
  String get connectWithFacebook;
  String get connectWithGoogle;
  String get usernameOrEmail;
  String get pleaseEnterUsernameOrEmail;
  String get password;
  String get pleaseEnterYourPassword;
  String get signIn;
  String get forgotPassword;
  String get forgotPasswordTitle;
  String get resetYourPasswordTitle;
  String get forgotPasswordInstruction;
  String get emailOrPhoneHint;
  String get pleaseEnterEmailOrPhone;
  String get sendCodeButton;
  String get newPasswordTitle;
  String get createNewPasswordHeading;
  String get createNewPasswordInstruction;
  String get newPasswordHint;
  String get confirmNewPasswordHint;
  String get passwordsDoNotMatch;
  String get updatePasswordButton;
  String get passwordUpdatedNotice;
  String get verificationTitle;
  String get verifyPhoneTitle;
  String get verifyEmailTitle;
  String get enterFourDigitCodeError;
  String get verifyCodeButton;
  String get resendCodeButton;
  String otpSentSms(String target);
  String otpSentEmail(String target);
  String otpResentSms(String target);
  String otpResentEmail(String target);

  // Onboarding & updated Auth copy
  String get onboardingTitle1;
  String get onboardingSubtitle1;
  String get onboardingTitle2;
  String get onboardingSubtitle2;
  String get onboardingTitle3;
  String get onboardingSubtitle3;
  String get nextButton;
  String get startNowButton;
  String get freshnessStartWithYou;
  String get freshnessJustATapAway;
  String get mailTab;
  String get phoneTab;
  String get userNameHint;
  String get emailAddressOrUsernameHint;
  String get yourPasswordHint;
  String get confirmYourPasswordHint;
  String get loginButton;
  String get signUpCtaButton;
  String get dontHaveAccountPrompt;
  String get signUpShort;
  String get forgetPasswordLink;
  String get continueWithFacebook;
  String get continueWithGoogle;
  String get continueWithApple;
  String get enterEmailToReset;
  String get enterPhoneToReset;
  String get enterYourEmailHint;
  String get sendVerificationCodeButton;
  String get confirmYourEmailTitle;
  String get confirmYourPhoneTitle;
  String get sentCodeToEmailSubtitle;
  String get sentCodeToPhoneSubtitle;
  String get resendCodeAfter;
  String get enterSixDigitCodeError;
  String get enterYourNewPasswordSubtitle;
  String get passwordMustContainLabel;
  String get ruleEightChars;
  String get ruleUppercase;
  String get ruleLowercase;
  String get ruleNumber;
  String get ruleSpecialChar;
  String get passwordRequirementsError;
  String get changeYourPasswordButton;

  // Currency & formatting
  String get currencyCode;
  String get shortCurrencySuffix;

  // Bottom navigation tabs
  String get navHome;
  String get navCategory;
  String get navSearch;
  String get navCart;
  String get navChatbot;
  String get navPay;
  String get navMore;
  String get navSettings;
  String get navProfile;

  // Common actions & states
  String get retry;
  String get viewAll;
  String get seeAll;
  String get clear;
  String get apply;
  String get cancel;
  String get confirm;
  String get save;
  String get copy;
  String get requiredField;
  String get loadingMessage;
  String get genericErrorTitle;
  String get genericErrorMessage;
  String get emptyListTitle;
  String get emptyListMessage;
  String addedToCartMessage(String productName);
  String addedCountWeightToCartMessage(
    int count,
    String productName,
    String weight,
  );

  // Home & Discovery
  String get deliverToLabel;
  String get addDestination;
  String get discoverNewProductsTitle;
  String get discoverTagline;
  String get buyNow;
  String get bannerDealsPrefix;
  String get bannerDealsHighlight;
  String get bannerDiscountBadge;
  String get bannerDealsDescription;
  String get popularTitle;
  String get popularItemsSuffix;
  String get popularItemsTitle;
  String get newFromStoreTitle;
  String get newOffersTitle;
  String get topRatedItemsTitle;
  String get recommendedForYouTitle;
  String get aislesOverline;
  String get spotlightTitle;
  String get specialOffersTitle;
  String get topPartnersOverline;
  String get shopByBrandsTitle;
  String get curatedOverline;
  String get shopDealsTitle;
  String get shopDealsSubtitle;
  String get catalogueOverline;
  String get shopByCategoryTitle;
  String get shopByCategorySubtitle;
  String get categoriesTitle;
  String get viewMore;
  String get limitedOffersTitle;
  String get exploreAll;
  String get mostSoldTitle;
  String get startingLabel;
  String get zMixBannerTitle;
  String get zMixBannerSubtitle;
  String get popMomoLabel;
  String get popSheklataLabel;
  String get popYogurtLabel;
  List<LocalizedCoverCard> get coverCards;
  String endsInLabel(String minutes, String seconds);

  // Search & Category
  String get searchPlaceholder;
  List<String> get searchAnimatedHints;
  String get searchInCategoryPlaceholder;
  String get popularSearchesOverline;
  List<String> get popularSearchTags;
  String get allProductsTitle;
  String get productsTitle;
  String get filterAll;
  String get filterOnSale;
  String get filterPopular;
  String get trendingLabel;
  String get matchingProductsTitle;
  String get filterLabel;

  // Product Detail
  String get productDetailsTitle;
  String get productNotFoundTitle;
  String get productNotFoundMessage;
  String get descriptionLabel;
  String get selectWeightLabel;
  String get quantityCountLabel;
  String get frequentlyBoughtTogether;
  List<String> get weightLabels;
  String addToCartWithPrice(String price);
  String shareProductMessage(String name, String price);
  String shareProductCopied(String name);

  // Cart & Checkout
  String get myCartTitle;
  String get morningDeliveryActive;
  String get emptyCartTitle;
  String get emptyCartMessage;
  String get exploreProductsCta;
  String get trendingCategoriesTitle;
  String get freshFromFarms;
  String get goesGreatWithTitle;
  String get pairAndSave;
  String get orderSummaryTitle;
  String get subtotalLabel;
  String get deliveryFeeLabel;
  String get coldPackagingLabel;
  String get totalLabel;
  String get discountLabel;
  String get serviceFeeLabel;
  String get goToCheckout;
  String get coldChainGuarantee;
  String get orderNoteTitle;
  String get orderNoteOptional;
  String get orderNoteHint;
  String get checkoutTitle;
  String get emptyCartCheckoutTitle;
  String get emptyCartCheckoutMessage;
  String get defaultAddressFallback;
  String get deliveryAddressOverline;
  String get deliveryAddressTitle;
  String get paymentMethodTitle;
  String get paymentCashOnDelivery;
  String get paymentCreditDebitCard;
  String get paymentRemasWallet;
  String get placingOrderLabel;
  String get orderPlacedSuccess;
  String get orderFailedMessage;
  String itemsCountLabel(int count);
  String checkoutItemsCountLabel(int count);
  String promoLabel(String code);
  String placeOrderWithPrice(String price);
  String localizedPaymentMethod(String method);

  // Account, Orders, Addresses, Settings, Help & Chatbot
  String get exploreSectionHeader;
  String get accountCareSectionHeader;
  String get logOut;
  String get logOutUppercase;
  String get pressBackAgainToExit;
  String get myOrdersTitle;
  String get orderDetailsTitle;
  String get noOrdersTitle;
  String get noOrdersMessage;
  String get startShoppingCta;
  String get noMatchingOrdersTitle;
  String get tryAnotherFilterMessage;
  String get showAllCta;
  String get orderAgain;
  String get getHelp;
  String get viewDetails;
  String get rateLabel;
  String get statusDelivered;
  String get statusOnTheWay;
  String get statusPreparing;
  String get statusCancelled;
  String get filterInProgress;
  String get orderStatusLabel;
  String get itemsAddedToCartNotice;
  String get deliveryAddressesTitle;
  String get addDestinationButton;
  String get addDestinationDialogTitle;
  String get noDestinationTitle;
  String get noDestinationMessage;
  String get defaultBadgeLabel;
  String get addressLabelHint;
  String get addressAreaHint;
  String get addressStreetHint;
  String get addressCityHint;
  String get addressDefaultLabel;
  String get addressDefaultCity;
  String get addressDefaultEta;
  String get favoritesTitle;
  String get noFavoritesTitle;
  String get noFavoritesMessage;
  String get browseProductsCta;
  String get promosTitle;
  String get noPromosTitle;
  String get noPromosMessage;
  String get rewardsTitle;
  String get availableRewardsTitle;
  String get claimedLabel;
  String get redeemLabel;
  String get settingsTitle;
  String get chooseProfilePictureTitle;
  String get profilePictureTitle;
  String get tapToChangeAvatarSubtitle;
  String get usernameTitle;
  String get changeUsernameTitle;
  String get fullNameLabel;
  String get usernameUpdatedNotice;
  String get changePhoneNumberTitle;
  String get newPhoneNumberLabel;
  String get sendOtpButton;
  String get darkThemeTitle;
  String get darkModeActive;
  String get lightModeActive;
  String get languageTitle;
  String get guestDisplayName;
  String get goldMemberTier;
  String get inviteAFriendTitle;
  String get chatWithUsTitle;
  String get helpAndFaqsTitle;
  String get faqHeading;
  String get chatbotTitle;
  String get chatbotHint;
  String get morningMilkingPassTitle;
  String get morningMilkingPassSubtitle;
  String get activeBadgeLabel;
  String get ordersBentoTitle;
  String get ordersBentoSubtitle;
  String get rewardsBentoTitle;
  String get rewardsBentoSubtitle;
  String activeCountBadge(int count);
  String clubTierLabel(String tier);
  String profileTierPointsLabel(String tier, int points);
  String orderIdLabel(String orderNumber);
  String mobileLabel(String phone);
  String ratedOrderNotice(String orderNumber, int stars);
  String itemQuantityCount(int count);
  String phoneUpdatedNotice(String phone);
  String destinationUpdatedNotice(String area);
  String deliveringToNotice(String address);
  String copiedCodeNotice(String code);
  String appliedPromoNotice(String code);
  String percentOffBadge(int value);
  String amountOffBadge(int amountEgp);
  String rewardPointsHero(int points);
  String rewardPointsTag(int points);
  String rewardRedeemedNotice(String title);
  List<LocalizedFaqItem> get faqs;
  List<LocalizedRewardItem> get rewardsList;
  String get chatbotGreeting;
  List<String> get chatbotQuickPrompts;
  String chatbotReply(String query);

  // Account role & Market wholesale
  String get accountTypeCustomerTitle;
  String get accountTypeCustomerSubtitle;
  String get accountTypeMarketTitle;
  String get accountTypeMarketSubtitle;
  String get wholesalePriceListTitle;
  String cartonsCountLabel(int count);
}
