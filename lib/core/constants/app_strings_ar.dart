import 'package:remas_land/core/constants/app_strings.dart';

/// Arabic copy implementation for Remas Land.
class AppStringsAr extends AppStrings {
  const AppStringsAr();

  @override
  String get brandName => AppStrings.brandNameAr;
  @override
  String get brandShortName => 'ريماس';
  @override
  String get brandPrivilegeLabel => 'العضوية المميزة';
  @override
  String get brandClubSubtitle => 'نادي المزرعة الطازجة';
  @override
  String get brandCardTitle => 'بطاقة ريماس';
  @override
  String get brandCardPromoHeading => 'وفّر في مشترياتك مع\nبطاقة ريماس';
  @override
  String get exploreBrandHeading => 'استكشف $brandName';
  @override
  String get brandVersionFooter => '$brandName القاهرة v2.4.1 • طازج يومياً';
  @override
  String get payTitle => 'محفظة ريماس والدفع';
  @override
  String get farmPartnerName => 'مزارع ريماس';
  @override
  String get brandLabName => AppStrings.brandLabNameAr;
  @override
  String get dairyTagline => 'ألبان ريماس لاند';
  @override
  String get dairyDescriptionBanner =>
      'حليب مصري طبيعي ١٠٠٪ وأجبان فاخرة وزبادي طازج تصلك مبردة يومياً من المزرعة.';

  @override
  String get welcomeBack => 'مرحباً بعودتك';
  @override
  String get greetingSignIn => 'أهلاً بك، سجل دخولك للمتابعة!';
  @override
  String get orLabel => 'أو';
  @override
  String get orUppercase => 'أو';
  @override
  String get createNewAccount => 'إنشاء حساب جديد';
  @override
  String get createAccountHeading => 'أهلاً بك! أنشئ حسابك';
  @override
  String get alreadyHaveAccountPrompt => 'لديك حساب بالفعل؟ ';
  @override
  String get signInShort => 'تسجيل الدخول';
  @override
  String get withEmail => 'بالبريد الإلكتروني';
  @override
  String get withPhone => 'برقم الهاتف';
  @override
  String get yourNameHint => 'الاسم بالكامل';
  @override
  String get pleaseEnterYourName => 'من فضلك أدخل اسمك';
  @override
  String get phoneNumberLabel => 'رقم الهاتف';
  @override
  String get emailAddressLabel => 'البريد الإلكتروني';
  @override
  String get pleaseEnterPhoneNumber => 'من فضلك أدخل رقم الهاتف';
  @override
  String get pleaseEnterEmail => 'من فضلك أدخل البريد الإلكتروني';
  @override
  String get passwordMinLengthError => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
  @override
  String get signUpButton => 'إنشاء حساب';
  @override
  String get connectWithFacebook => 'المتابعة عبر فيسبوك';
  @override
  String get connectWithGoogle => 'المتابعة عبر جوجل';
  @override
  String get usernameOrEmail => 'اسم المستخدم أو البريد الإلكتروني';
  @override
  String get pleaseEnterUsernameOrEmail => 'من فضلك أدخل اسم المستخدم أو البريد';
  @override
  String get password => 'كلمة المرور';
  @override
  String get pleaseEnterYourPassword => 'من فضلك أدخل كلمة المرور';
  @override
  String get signIn => 'تسجيل الدخول';
  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';
  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';
  @override
  String get resetYourPasswordTitle => 'إعادة تعيين كلمة المرور';
  @override
  String get forgotPasswordInstruction =>
      'أدخل بريدك الإلكتروني أو رقم هاتفك وسنرسل لك رمز التحقق.';
  @override
  String get emailOrPhoneHint => 'البريد الإلكتروني أو رقم الهاتف';
  @override
  String get pleaseEnterEmailOrPhone => 'من فضلك أدخل البريد أو رقم الهاتف';
  @override
  String get sendCodeButton => 'إرسال الرمز';
  @override
  String get newPasswordTitle => 'كلمة مرور جديدة';
  @override
  String get createNewPasswordHeading => 'إنشاء كلمة مرور جديدة';
  @override
  String get createNewPasswordInstruction =>
      'أدخل كلمة المرور الجديدة وأكدها أدناه.';
  @override
  String get newPasswordHint => 'كلمة المرور الجديدة';
  @override
  String get confirmNewPasswordHint => 'تأكيد كلمة المرور الجديدة';
  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';
  @override
  String get updatePasswordButton => 'تحديث كلمة المرور';
  @override
  String get passwordUpdatedNotice =>
      'تم تحديث كلمة المرور! يرجى تسجيل الدخول بكلمة المرور الجديدة.';
  @override
  String get verificationTitle => 'التحقق';
  @override
  String get verifyPhoneTitle => 'تأكيد رقم الهاتف';
  @override
  String get verifyEmailTitle => 'تأكيد البريد الإلكتروني';
  @override
  String get enterFourDigitCodeError => 'من فضلك أدخل رمز التحقق المكون من 4 أرقام.';
  @override
  String get verifyCodeButton => 'تأكيد الرمز';
  @override
  String get resendCodeButton => 'إعادة إرسال الرمز';
  @override
  String otpSentSms(String target) =>
      'أرسلنا رمز تحقق مكون من 4 أرقام عبر SMS إلى $target';
  @override
  String otpSentEmail(String target) =>
      'أرسلنا رمز تحقق مكون من 4 أرقام إلى بريدك $target';
  @override
  String otpResentSms(String target) => 'تمت إعادة إرسال رسالة التحقق إلى $target';
  @override
  String otpResentEmail(String target) => 'تمت إعادة إرسال رمز البريد إلى $target';

  @override
  String get onboardingTitle1 => 'كل ما تحتاجه بلمسة واحدة';
  @override
  String get onboardingSubtitle1 =>
      'تصفح تشكيلة واسعة من منتجات الألبان الطازجة واختر ما تفضله بسهولة.';
  @override
  String get onboardingTitle2 => 'الطزاجة تصلك حتى باب منزلك';
  @override
  String get onboardingSubtitle2 =>
      'احصل على منتجات الألبان المفضلة لديك بتوصيل سريع أينما كنت.';
  @override
  String get onboardingTitle3 => 'جودة في كل منتج';
  @override
  String get onboardingSubtitle3 =>
      'استمتع بمنتجات ألبان مختارة بعناية بالجودة والطزاجة التي تستحقها.';
  @override
  String get nextButton => 'التالي';
  @override
  String get startNowButton => 'ابدأ الآن';
  @override
  String get freshnessStartWithYou => 'الطزاجة تبدأ معك!';
  @override
  String get freshnessJustATapAway => 'الطزاجة على بُعد لمسة واحدة.';
  @override
  String get mailTab => 'البريد';
  @override
  String get phoneTab => 'الهاتف';
  @override
  String get userNameHint => 'اسم المستخدم';
  @override
  String get emailAddressOrUsernameHint => 'البريد الإلكتروني أو اسم المستخدم';
  @override
  String get yourPasswordHint => 'كلمة المرور';
  @override
  String get confirmYourPasswordHint => 'تأكيد كلمة المرور';
  @override
  String get loginButton => 'تسجيل الدخول';
  @override
  String get signUpCtaButton => 'إنشاء حساب';
  @override
  String get dontHaveAccountPrompt => 'ليس لديك حساب؟ ';
  @override
  String get signUpShort => 'إنشاء حساب';
  @override
  String get forgetPasswordLink => 'نسيت كلمة المرور؟';
  @override
  String get continueWithFacebook => 'المتابعة عبر فيسبوك';
  @override
  String get continueWithGoogle => 'المتابعة عبر جوجل';
  @override
  String get enterEmailToReset =>
      'أدخل بريدك الإلكتروني لإعادة تعيين كلمة المرور';
  @override
  String get enterPhoneToReset => 'أدخل رقم هاتفك لإعادة تعيين كلمة المرور';
  @override
  String get enterYourEmailHint => 'أدخل بريدك الإلكتروني';
  @override
  String get sendVerificationCodeButton => 'إرسال رمز التحقق';
  @override
  String get confirmYourEmailTitle => 'تأكيد بريدك الإلكتروني';
  @override
  String get confirmYourPhoneTitle => 'تأكيد رقم هاتفك';
  @override
  String get sentCodeToEmailSubtitle =>
      'لقد أرسلنا رمز تحقق إلى بريدك الإلكتروني';
  @override
  String get sentCodeToPhoneSubtitle => 'لقد أرسلنا رمز تحقق إلى رقم هاتفك';
  @override
  String get resendCodeAfter => 'إعادة إرسال الرمز بعد';
  @override
  String get enterSixDigitCodeError =>
      'من فضلك أدخل رمز التحقق المكون من 6 أرقام.';
  @override
  String get enterYourNewPasswordSubtitle => 'أدخل كلمة المرور الجديدة';
  @override
  String get passwordMustContainLabel => 'يجب أن تحتوي كلمة المرور على!';
  @override
  String get ruleEightChars => '8 أحرف على الأقل';
  @override
  String get ruleUppercase => 'حرف كبير واحد على الأقل';
  @override
  String get ruleLowercase => 'حرف صغير واحد على الأقل';
  @override
  String get ruleNumber => 'رقم واحد على الأقل';
  @override
  String get ruleSpecialChar => 'رمز خاص واحد على الأقل';
  @override
  String get passwordRequirementsError =>
      'يرجى استيفاء جميع شروط كلمة المرور.';
  @override
  String get changeYourPasswordButton => 'تغيير كلمة المرور';

  @override
  String get currencyCode => 'ج.م';
  @override
  String get shortCurrencySuffix => ' ج.م';

  @override
  String get navHome => 'الرئيسية';
  @override
  String get navCategory => 'الأقسام';
  @override
  String get navSearch => 'البحث';
  @override
  String get navCart => 'السلة';
  @override
  String get navChatbot => 'المساعد';
  @override
  String get navPay => 'الدفع';
  @override
  String get navMore => 'المزيد';
  @override
  String get navSettings => 'الإعدادات';
  @override
  String get navProfile => 'حسابي';

  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get viewAll => 'عرض الكل';
  @override
  String get seeAll => 'عرض الكل';
  @override
  String get clear => 'مسح';
  @override
  String get apply => 'تطبيق';
  @override
  String get cancel => 'إلغاء';
  @override
  String get confirm => 'تأكيد';
  @override
  String get save => 'حفظ';
  @override
  String get copy => 'نسخ';
  @override
  String get requiredField => 'مطلوب';
  @override
  String get loadingMessage => 'جارٍ تحميل منتجات الألبان الطازجة...';
  @override
  String get genericErrorTitle => 'حدث خطأ ما';
  @override
  String get genericErrorMessage =>
      'تعذر تحميل هذا المحتوى الآن. يرجى المحاولة مرة أخرى.';
  @override
  String get emptyListTitle => 'لا يوجد محتوى هنا بعد';
  @override
  String get emptyListMessage => 'تحقق لاحقاً أو قم بتغيير خيارات البحث.';
  @override
  String addedToCartMessage(String productName) =>
      'تمت إضافة $productName إلى السلة';
  @override
  String addedCountWeightToCartMessage(
    int count,
    String productName,
    String weight,
  ) =>
      'تمت إضافة $count × $productName ($weight) إلى السلة';

  @override
  String get deliverToLabel => 'التوصيل إلى';
  @override
  String get addDestination => 'أضف عنوان التوصيل';
  @override
  String get discoverNewProductsTitle => 'اكتشف منتجاتنا الجديدة';
  @override
  String get discoverTagline => 'نقدم لك أجود أنواع الأجبان والألبان الطازجة.';
  @override
  String get buyNow => 'اشترِ الآن';
  @override
  String get bannerDealsPrefix => 'عروض طازجة ، ';
  @override
  String get bannerDealsHighlight => 'توفير طازج!';
  @override
  String get bannerDiscountBadge => 'خصم حتى 10%';
  @override
  String get bannerDealsDescription =>
      'استمتع بعروض حصرية على منتجات الألبان المفضلة لديك.';
  @override
  String get popularTitle => 'الأكثر ';
  @override
  String get popularItemsSuffix => 'طلباً';
  @override
  String get popularItemsTitle => 'المنتجات الشائعة';
  @override
  String get newFromStoreTitle => 'جديد متجر ريماس';
  @override
  String get newOffersTitle => 'عروض جديدة';
  @override
  String get topRatedItemsTitle => 'الأعلى تقييماً';
  @override
  String get recommendedForYouTitle => 'مقترحات لك';
  @override
  String get aislesOverline => 'الأقسام والمختارات';
  @override
  String get spotlightTitle => 'تحت الضوء';
  @override
  String get specialOffersTitle => 'عروض خاصة';
  @override
  String get topPartnersOverline => 'شركاء الجودة';
  @override
  String get shopByBrandsTitle => 'تسوق حسب العلامة التجارية';
  @override
  String get curatedOverline => 'عروض مختارة';
  @override
  String get shopDealsTitle => 'تسوق الباقات والعروض';
  @override
  String get shopDealsSubtitle => 'باقات حصرية ومختارات موسمية';
  @override
  String get catalogueOverline => 'دليل المنتجات';
  @override
  String get shopByCategoryTitle => 'تسوق حسب القسم';
  @override
  String get shopByCategorySubtitle => 'تصفح جميع أقسام الألبان الطازجة';
  @override
  String get categoriesTitle => 'الأقسام';
  @override
  String get viewMore => 'عرض المزيد';
  @override
  String get limitedOffersTitle => 'عروض محدودة';
  @override
  String get exploreAll => 'استكشف الكل';
  @override
  String get mostSoldTitle => 'الأكثر مبيعاً';
  @override
  String get startingLabel => 'تبدأ من';
  @override
  String get zMixBannerTitle => 'زِد ميكس الجديد كلياً';
  @override
  String get zMixBannerSubtitle => 'بـ ٣ نكهات مختلفة';
  @override
  String get popMomoLabel => 'مومو';
  @override
  String get popSheklataLabel => 'شيكولاتة';
  @override
  String get popYogurtLabel => 'زبادي';
  @override
  List<LocalizedCoverCard> get coverCards => const [
        LocalizedCoverCard(
          headline: 'طعم أكثر .. بسعر أقل',
          subline1: 'عروض ريماس لاند',
          subline2: 'خصم حتى ١٠٪',
          priceLabel: 'أسعار تبدأ من',
          priceValue: '80 جنيه',
        ),
        LocalizedCoverCard(
          headline: 'حليب طازج .. جودة يومية',
          subline1: 'منتجات ألبان طبيعية ١٠٠٪',
          subline2: 'توصيل مبرد لباب البيت',
          priceLabel: 'أسعار تبدأ من',
          priceValue: '45 جنيه',
        ),
        LocalizedCoverCard(
          headline: 'أجبان كريمي .. طعم أصيل',
          subline1: 'تشكيلة جبن ريماس لاند',
          subline2: 'مكونات طبيعية بالكامل',
          priceLabel: 'أسعار تبدأ من',
          priceValue: '65 جنيه',
        ),
      ];
  @override
  String endsInLabel(String minutes, String seconds) =>
      'ينتهي خلال $minutes:$seconds';

  @override
  String get searchPlaceholder => 'ابحث عن الحليب، الجبن، الحلويات...';
  @override
  List<String> get searchAnimatedHints => const [
        'ابحث عن الجبن',
        'ابحث عن الحليب',
        'ابحث عن الزبادي',
        'ابحث عن القشطة',
        'ابحث عن الشيكولاتة',
      ];
  @override
  String get searchInCategoryPlaceholder => 'ابحث داخل هذا القسم...';
  @override
  String get popularSearchesOverline => 'عمليات البحث الشائعة';
  @override
  List<String> get popularSearchTags => const [
        'لبن',
        'جبنة',
        'زبادي',
        'مورتة',
        'شيكولاتة',
        'قشطة',
      ];
  @override
  String get allProductsTitle => 'جميع المنتجات';
  @override
  String get productsTitle => 'المنتجات';
  @override
  String get filterAll => 'الكل';
  @override
  String get filterOnSale => 'عروض';
  @override
  String get filterPopular => 'الأكثر طلباً';
  @override
  String get trendingLabel => 'رائج الآن';
  @override
  String get matchingProductsTitle => 'المنتجات المطابقة';
  @override
  String get filterLabel => 'تصفية';

  @override
  String get productDetailsTitle => 'تفاصيل المنتج';
  @override
  String get productNotFoundTitle => 'المنتج غير موجود';
  @override
  String get productNotFoundMessage => 'قد يكون هذا المنتج قد تمت إزالته.';
  @override
  String get descriptionLabel => 'الوصف';
  @override
  String get selectWeightLabel => 'اختر الوزن';
  @override
  String get quantityCountLabel => 'الكمية (بالعدد)';
  @override
  String get frequentlyBoughtTogether => 'يُشترى معاً غالباً';
  @override
  List<String> get weightLabels => const ['٢٥٠ جم', '٥٠٠ جم', '١ كجم', '٢ كجم'];
  @override
  String addToCartWithPrice(String price) => 'أضف إلى السلة • $price';
  @override
  String shareProductMessage(String name, String price) =>
      'شاهد $name ($price) على $brandName!';
  @override
  String shareProductCopied(String name) => 'تم نسخ رابط $name للمشاركة!';

  @override
  String get myCartTitle => 'سلتي';
  @override
  String get morningDeliveryActive => 'التوصيل الصباحي مفعّل';
  @override
  String get emptyCartTitle => 'لم تُضف منتجات بعد';
  @override
  String get emptyCartMessage =>
      'يبدو أنك لم تضف أي منتجات إلى السلة بعد. استكشف الحليب الطازج والأجبان الفاخرة والشيكولاتة.';
  @override
  String get exploreProductsCta => 'استكشف المنتجات';
  @override
  String get trendingCategoriesTitle => 'أقسام رائجة';
  @override
  String get freshFromFarms => 'طازج من المزارع';
  @override
  String get goesGreatWithTitle => 'يتناسب مع';
  @override
  String get pairAndSave => 'أضف ووفّر';
  @override
  String get orderSummaryTitle => 'ملخص الطلب';
  @override
  String get subtotalLabel => 'المجموع الفرعي';
  @override
  String get deliveryFeeLabel => 'رسوم التوصيل';
  @override
  String get coldPackagingLabel => 'تغليف مبرد';
  @override
  String get totalLabel => 'الإجمالي';
  @override
  String get discountLabel => 'الخصم';
  @override
  String get serviceFeeLabel => 'رسوم الخدمة';
  @override
  String get goToCheckout => 'إتمام الطلب';
  @override
  String get coldChainGuarantee => 'ضمان التوصيل المبرد والطازج';
  @override
  String get orderNoteTitle => 'ملاحظات التوصيل / الطلب';
  @override
  String get orderNoteOptional => 'اختياري';
  @override
  String get orderNoteHint =>
      'أضف ملاحظة للمندوب أو طلباً خاصاً (مثل: الاتصال عند الوصول، الترك عند الباب)...';
  @override
  String get checkoutTitle => 'إتمام الشراء';
  @override
  String get emptyCartCheckoutTitle => 'سلتك فارغة';
  @override
  String get emptyCartCheckoutMessage => 'أضف منتجات ألبان طازجة قبل إتمام الطلب.';
  @override
  String get defaultAddressFallback => 'الزمالك، القاهرة';
  @override
  String get deliveryAddressOverline => 'عنوان التوصيل';
  @override
  String get deliveryAddressTitle => 'عنوان التوصيل';
  @override
  String get paymentMethodTitle => 'طريقة الدفع';
  @override
  String get paymentCashOnDelivery => 'الدفع عند الاستلام';
  @override
  String get paymentCreditDebitCard => 'بطاقة ائتمان / خصم';
  @override
  String get paymentRemasWallet => 'محفظة ريماس';
  @override
  String get placingOrderLabel => 'جارٍ تنفيذ الطلب...';
  @override
  String get orderPlacedSuccess => 'تم إرسال الطلب بنجاح!';
  @override
  String get orderFailedMessage => 'تعذر تنفيذ الطلب';
  @override
  String itemsCountLabel(int count) => '$count ${count == 1 ? 'منتج' : 'منتجات'}';
  @override
  String checkoutItemsCountLabel(int count) => 'المنتجات ($count)';
  @override
  String promoLabel(String code) => 'كود الخصم ($code)';
  @override
  String placeOrderWithPrice(String price) => 'تأكيد الطلب • $price';
  @override
  String localizedPaymentMethod(String method) {
    return switch (method) {
      'Cash on Delivery' => paymentCashOnDelivery,
      'Credit / Debit Card' => paymentCreditDebitCard,
      'Remas Wallet' => paymentRemasWallet,
      _ => method,
    };
  }

  @override
  String get exploreSectionHeader => 'استكشف';
  @override
  String get accountCareSectionHeader => 'الحساب والدعم';
  @override
  String get logOut => 'تسجيل الخروج';
  @override
  String get logOutUppercase => 'تسجيل الخروج';
  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';
  @override
  String get myOrdersTitle => 'طلباتي';
  @override
  String get orderDetailsTitle => 'تفاصيل الطلب';
  @override
  String get noOrdersTitle => 'لا توجد طلبات بعد';
  @override
  String get noOrdersMessage => 'ستظهر طلباتك التي تم إرسالها هنا.';
  @override
  String get startShoppingCta => 'ابدأ التسوق';
  @override
  String get noMatchingOrdersTitle => 'لا توجد طلبات مطابقة';
  @override
  String get tryAnotherFilterMessage => 'جرّب اختيار تصفية أخرى.';
  @override
  String get showAllCta => 'عرض الكل';
  @override
  String get orderAgain => 'اطلب مجدداً';
  @override
  String get getHelp => 'مساعدة';
  @override
  String get viewDetails => 'عرض التفاصيل';
  @override
  String get rateLabel => 'التقييم';
  @override
  String get statusDelivered => 'تم التوصيل';
  @override
  String get statusOnTheWay => 'في الطريق';
  @override
  String get statusPreparing => 'قيد التجهيز';
  @override
  String get statusCancelled => 'ملغي';
  @override
  String get filterInProgress => 'قيد التنفيذ';
  @override
  String get orderStatusLabel => 'الحالة';
  @override
  String get itemsAddedToCartNotice => 'تمت إضافة المنتجات إلى السلة';
  @override
  String get deliveryAddressesTitle => 'عناوين التوصيل';
  @override
  String get addDestinationButton => 'إضافة عنوان';
  @override
  String get addDestinationDialogTitle => 'إضافة عنوان توصيل';
  @override
  String get noDestinationTitle => 'لا يوجد عنوان توصيل';
  @override
  String get noDestinationMessage => 'أضف عنوانك ليظهر في الصفحة الرئيسية.';
  @override
  String get defaultBadgeLabel => 'افتراضي';
  @override
  String get addressLabelHint => 'التسمية (المنزل / العمل)';
  @override
  String get addressAreaHint => 'المنطقة (مثال: المعادي)';
  @override
  String get addressStreetHint => 'الشارع / العقار';
  @override
  String get addressCityHint => 'المدينة';
  @override
  String get addressDefaultLabel => 'المنزل';
  @override
  String get addressDefaultCity => 'القاهرة';
  @override
  String get addressDefaultEta => '٢٥-٣٥ دقيقة';
  @override
  String get favoritesTitle => 'المفضلة والقوائم المحفوظة';
  @override
  String get noFavoritesTitle => 'لا توجد مفضلات بعد';
  @override
  String get noFavoritesMessage =>
      'اضغط على رمز القلب في أي منتج لحفظه هنا للوصول السريع.';
  @override
  String get browseProductsCta => 'تصفح المنتجات';
  @override
  String get promosTitle => 'أكواد الخصم والقسائم';
  @override
  String get noPromosTitle => 'لا توجد أكواد خصم حالياً';
  @override
  String get noPromosMessage => 'تابعنا قريباً لأحدث عروض ريماس لاند.';
  @override
  String get rewardsTitle => 'المكافآت';
  @override
  String get availableRewardsTitle => 'المكافآت المتاحة';
  @override
  String get claimedLabel => 'تم الاستبدال';
  @override
  String get redeemLabel => 'استبدال';
  @override
  String get settingsTitle => 'الإعدادات والتفضيلات';
  @override
  String get chooseProfilePictureTitle => 'اختر صورة الملف الشخصي';
  @override
  String get profilePictureTitle => 'الصورة الشخصية';
  @override
  String get tapToChangeAvatarSubtitle => 'اضغط لتغيير الصورة';
  @override
  String get usernameTitle => 'اسم المستخدم';
  @override
  String get changeUsernameTitle => 'تغيير اسم المستخدم';
  @override
  String get fullNameLabel => 'الاسم الكامل';
  @override
  String get usernameUpdatedNotice => 'تم تحديث اسم المستخدم';
  @override
  String get changePhoneNumberTitle => 'تغيير رقم الهاتف';
  @override
  String get newPhoneNumberLabel => 'رقم الهاتف الجديد';
  @override
  String get sendOtpButton => 'إرسال رمز التحقق';
  @override
  String get darkThemeTitle => 'الوضع الداكن';
  @override
  String get darkModeActive => 'الوضع الداكن مفعّل';
  @override
  String get lightModeActive => 'الوضع الفاتح مفعّل';
  @override
  String get languageTitle => 'اللغة';
  @override
  String get guestDisplayName => 'زائر ريماس';
  @override
  String get goldMemberTier => 'عضوية ذهبية';
  @override
  String get inviteAFriendTitle => 'ادعُ صديقاً';
  @override
  String get chatWithUsTitle => 'تحدث معنا';
  @override
  String get helpAndFaqsTitle => 'المساعدة والأسئلة الشائعة';
  @override
  String get faqHeading => 'الأسئلة الشائعة';
  @override
  String get chatbotTitle => 'مساعد ريماس';
  @override
  String get chatbotHint => 'اسأل مساعد ريماس...';
  @override
  String get morningMilkingPassTitle => 'اشتراك التوصيل الصباحي';
  @override
  String get morningMilkingPassSubtitle => 'ضمان التوصيل قبل الساعة ٧:٠٠ صباحاً';
  @override
  String get activeBadgeLabel => 'نشط';
  @override
  String get ordersBentoTitle => 'الطلبات';
  @override
  String get ordersBentoSubtitle => 'تتبّع وأعد الطلب بسهولة';
  @override
  String get rewardsBentoTitle => 'المكافآت';
  @override
  String get rewardsBentoSubtitle => 'هدايا وحلويات جاهزة';

  @override
  String activeCountBadge(int count) => '$count نشط';
  @override
  String clubTierLabel(String tier) => 'نادي الحليب البلدي • $tier';
  @override
  String profileTierPointsLabel(String tier, int points) => '$tier • $points نقطة';
  @override
  String orderIdLabel(String orderNumber) => 'رقم الطلب: $orderNumber';
  @override
  String mobileLabel(String phone) => 'الهاتف: $phone';
  @override
  String ratedOrderNotice(String orderNumber, int stars) =>
      'تم تقييم $orderNumber بـ $stars/5 نجوم';
  @override
  String itemQuantityCount(int count) => '$count ${count == 1 ? 'منتج' : 'منتجات'}';
  @override
  String phoneUpdatedNotice(String phone) =>
      'تم التحقق من رقم الهاتف وتحديثه إلى $phone';
  @override
  String destinationUpdatedNotice(String area) => 'تم تحديث الوجهة إلى $area';
  @override
  String deliveringToNotice(String address) => 'التوصيل إلى $address';
  @override
  String copiedCodeNotice(String code) => 'تم نسخ $code';
  @override
  String appliedPromoNotice(String code) => 'تم تطبيق $code على سلتك';
  @override
  String percentOffBadge(int value) => 'خصم $value٪';
  @override
  String amountOffBadge(int amountEgp) => 'خصم $amountEgp $currencyCode';
  @override
  String rewardPointsHero(int points) => '$points نقطة';
  @override
  String rewardPointsTag(int points) => '$points نقطة';
  @override
  String rewardRedeemedNotice(String title) => 'تم استبدال "$title" بنجاح!';

  @override
  List<LocalizedFaqItem> get faqs => const [
        LocalizedFaqItem(
          question: 'ما مدى سرعة التوصيل الصباحي في ريماس لاند؟',
          answer:
              'الطلبات المسجلة قبل الساعة ١١ مساءً تصل طازجة في صباح اليوم التالي بين ٦ و١٠ صباحاً في سيارات مبردة.',
        ),
        LocalizedFaqItem(
          question: 'كيف تضمنون برودة المنتجات وجودتها؟',
          answer:
              'تُغلف كل طلبات الألبان بحافظات حرارية وأكياس تبريد بدرجة ٢ إلى ٤ مئوية من المزرعة وحتى باب منزلك.',
        ),
        LocalizedFaqItem(
          question: 'هل يمكنني طلب المنتجات بالوزن أو بالعدد؟',
          answer:
              'نعم! في صفحة تفاصيل المنتج يمكنك اختيار الوزن المناسب (٢٥٠ جم، ٥٠٠ جم، ١ كجم، ٢ كجم) بالإضافة إلى العدد.',
        ),
        LocalizedFaqItem(
          question: 'كيف أغيّر عنوان التوصيل الخاص بي؟',
          answer:
              'اضغط على "التوصيل إلى" في أعلى الرئيسية أو انتقل إلى الإعدادات ← عنوان التوصيل لإضافة أو تغيير عنوانك.',
        ),
      ];

  @override
  List<LocalizedRewardItem> get rewardsList => const [
        LocalizedRewardItem(
          id: 'reward_free_delivery',
          title: 'توصيل صباحي مجاني',
          description: 'صالح على طلبك القادم قبل الساعة ١٠ صباحاً.',
          points: 150,
        ),
        LocalizedRewardItem(
          id: 'reward_dairy_discount',
          title: 'خصم ٢٥ ج.م على الألبان الطازجة',
          description: 'خصم فوري على الحليب واللبن الرايب والزبادي.',
          points: 250,
        ),
        LocalizedRewardItem(
          id: 'reward_free_qashtouta',
          title: 'عبوة شيكولاتة ميني مجانية',
          description: 'احصل على تحلية مجانية مع أي طلب.',
          points: 350,
        ),
        LocalizedRewardItem(
          id: 'reward_cheese_discount',
          title: 'خصم ١٥٪ على الأجبان الفاخرة',
          description: 'وفّر على الشيدر والقريش والقشطة المبسترة.',
          points: 500,
        ),
      ];

  @override
  String get chatbotGreeting =>
      'أهلاً بك! أنا مساعد ألبان ريماس لاند. اسألني عن الحليب الطازج، الأجبان، العروض أو التوصيل!';

  @override
  List<String> get chatbotQuickPrompts => const [
        'عروض اليوم؟',
        'مواعيد التوصيل؟',
        'أفضل جبنة طازجة؟',
        'تتبع طلبي',
      ];

  @override
  String chatbotReply(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('offer') ||
        lower.contains('promo') ||
        query.contains('عرض') ||
        query.contains('عروض') ||
        query.contains('خصم')) {
      return 'يمكنك الاطلاع على جميع الخصومات في قسم "عروض جديدة" بالرئيسية أو استخدام كود FRESH15 في السلة!';
    }
    if (lower.contains('deliver') ||
        lower.contains('hour') ||
        query.contains('توصيل') ||
        query.contains('مواعيد')) {
      return 'نوصل يومياً في سيارات مبردة من الساعة ٦:٠٠ صباحاً حتى ١٠:٠٠ مساءً في القاهرة والجيزة.';
    }
    if (lower.contains('cheese') ||
        query.contains('جبن') ||
        query.contains('جبنة')) {
      return 'أفضل الأجبان لدينا هي رول شيدر ريماس لاند، والجبنة القريش الطازجة، والجبنة الكريمي السبريد!';
    }
    if (lower.contains('order') ||
        lower.contains('track') ||
        query.contains('طلب') ||
        query.contains('تتبع')) {
      return 'يمكنك متابعة جميع طلباتك الحالية والسابقة في أي وقت من خلال حسابي ← طلباتي.';
    }
    return 'شكراً لتواصلك! تصفح قسم الأقسام للاستمتاع بالحليب الطازج والزبادي والأجبان والشيكولاتة.';
  }

  @override
  String get accountTypeCustomerTitle => 'عميل';
  @override
  String get accountTypeCustomerSubtitle => 'للمنزل والعائلة';
  @override
  String get accountTypeMarketTitle => 'ماركت';
  @override
  String get accountTypeMarketSubtitle => 'للمحلات والجملة';
  @override
  String get wholesalePriceListTitle => 'قائمة أسعار الجملة';
  @override
  String cartonsCountLabel(int count) {
    if (count <= 0) return 'أضف كرتونة';
    if (count == 1) return 'كرتونة واحدة';
    if (count == 2) return 'كرتونتان';
    return '$count كراتين';
  }
}
