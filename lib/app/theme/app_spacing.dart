import 'package:flutter/material.dart';

/// Spacing and component dimension tokens extracted from Figma.
abstract final class AppSpacing {
  // Base spacing scale
  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double tight = 6;
  static const double sm = 8;
  static const double compact = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double sectionGap = 24;
  static const double sectionGapLg = 28;

  // Screen layout padding
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: lg,
  );
  static const EdgeInsets cardPaddingSm = EdgeInsets.all(sm);
  static const EdgeInsets cardPaddingMd = EdgeInsets.all(md);
  static const EdgeInsets cardPaddingLg = EdgeInsets.all(lg);

  // Bottom clearances for curved navigation bar
  static const double navBarClearance = 108;
  static const double navBarClearanceLg = 116;
  static const double navBarClearanceXl = 120;
  static const double fabClearance = 96;

  // Component heights & sizes
  static const double bottomNavHeight = 64;
  static const double homeHeaderHeight = 80;
  static const double searchBarHeight = 48;
  static const double categorySearchHeight = 38;
  static const double chipBarHeight = 36;
  static const double buttonHeightSm = 32;
  static const double buttonHeightBanner = 36;
  static const double buttonHeightMd = 48;
  static const double buttonHeightLg = 50;
  static const double buttonHeightPrimary = 52;
  static const double iconCircleSm = 32;
  static const double iconCircleMd = 36;
  static const double iconCircleLg = 40;
  static const double stepperButtonSm = 24;
  static const double stepperButtonMd = 28;
  static const double productThumbSm = 44;
  static const double productThumbMd = 48;
  static const double productThumbLg = 64;
  static const double productThumbXl = 72;
  static const double productThumbHero = 80;
  static const double spotlightCardWidth = 172;
  static const double spotlightImageHeight = 128;
  static const double categoryGridImageHeight = 151;
  static const double productRailCardWidth = 158;
  static const double productRailHeight = 206;
  static const double offersRailHeight = 204;
  static const double recommendedCardHeight = 87;
  static const double productDetailHeroHeight = 250;

  // Icon & avatar sizing
  static const double iconSizeXs = 14;
  static const double iconSizeSm = 16;
  static const double iconSizeMd = 18;
  static const double iconSizeLg = 20;
  static const double iconSizeXl = 22;
  static const double avatarRadiusSm = 22;
  static const double avatarRadiusMd = 24;
  static const double avatarRadiusLg = 28;
  static const double avatarRadiusXl = 30;
  static const double avatarRadiusHero = 36;
  static const double otpBoxWidth = 48;
  static const double otpBoxHeight = 48;
  static const double authInputHeight = 58;
  static const double authButtonHeight = 48;
  static const double authSocialButtonHeight = 44;
  static const double authIconSize = 24;
  static const double authMascotWidth = 78;
  static const double authMascotHeight = 113;
  static const double authLogoWidth = 139;
  static const double authLogoHeight = 40;
  static const double onboardingSectionGap = 48;
  static const double authCheckboxSize = 15;
}
