import 'package:flutter/material.dart';

/// Color tokens extracted from the Remas Land Figma design system.
abstract final class AppColors {
  static const Color transparent = Colors.transparent;

  // Primary brand colors (#173146)
  static const Color primary = Color(0xFF173146);
  static const Color primaryBright = Color(0xFF173146);
  static const Color primaryDark = Color(0xFF102536);
  static const Color primaryDeep = Color(0xFF0A1926);
  static const Color navNavy = Color(0xFF173146);
  static const Color navTeal = Color(0xFF00C3D0);

  // Dark mode surfaces & text
  static const Color darkScaffoldBg = Color(0xFF0B131E);
  static const Color darkSurface = Color(0xFF132234);
  static const Color darkSurfaceTint = Color(0xFF1B2E44);
  static const Color darkNavBg = Color(0xFF0F2133);
  static const Color darkBorder = Color(0xFF283C54);
  static const Color darkInkPrimary = Color(0xFFF1F5F9);
  static const Color darkInkSecondary = Color(0xFFCBD5E1);
  static const Color darkInkMuted = Color(0xFF94A3B8);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkErrorTint = Color(0x33F87171);
  static const Color darkCoverCardGradientStart = Color(0xFF17283B);
  static const Color darkCoverCardGradientEnd = Color(0xFF20364F);

  // Backgrounds & surfaces
  static const Color scaffoldBg = Color(0xFFF9F9FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceNav = Color(0xF2FFFFFF);
  static const Color surfaceHeader = Color(0xE6F9F9FF);
  static const Color surfaceTint = Color(0xFFF0F3FF);
  static const Color surfaceTintStrong = Color(0xFFE7EEFF);
  static const Color inputSurface = Color(0xFFF5F7FA);
  static const Color badgeTint = Color(0xFFDEE8FF);
  static const Color pillTint = Color(0xFFDCE1FF);
  static const Color dotInactive = Color(0xFFD8E3FB);
  static const Color surfaceSoft = Color(0xFFEFF6FF);

  // Home alternating section backgrounds
  static const Color homeSectionDiscoverBg = Color(0xFFFDF5E6);
  static const Color homeSectionOffersBg = Color(0xFFFFF0E8);
  static const Color homeSectionTopRatedBg = Color(0xFFE9F7F8);
  static const Color darkHomeSectionDiscoverBg = Color(0xFF1A1E29);
  static const Color darkHomeSectionOffersBg = Color(0xFF211B24);
  static const Color darkHomeSectionTopRatedBg = Color(0xFF10222C);

  // Gradients & promotional banners
  static const Color coverCardGradientStart = Color(0xFFF2F2F7);
  static const Color coverCardGradientEnd = Color(0xFFD4D4E0);
  static const Color zMixBannerStart = Color(0xFF262432);
  static const Color zMixBannerEnd = Color(0xFFDC2626);
  static const Color categoryBannerGradientEnd = Color(0xFF275B86);
  static const Color morningPassGradientMid = Color(0xFF1F5785);
  static const Color exploreOverlayDark = Color(0xCC111C2D);

  // Popular item pills
  static const Color popularMomoBorder = Color(0xFFFA77FD);
  static const Color popularMomoText = Color(0xFF773E66);
  static const Color popularSheklataAccent = Color(0xFFAC7F5E);
  static const Color popularYogurtAccent = Color(0xFF013C6A);

  // Bento card accents
  static const Color bentoOrdersIconBg = Color(0x1A1D4ED8);
  static const Color bentoOrdersGlow = Color(0x0D0037B0);
  static const Color bentoRewardsGlow = Color(0x1AFE932C);

  // Text & ink
  static const Color inkPrimary = Color(0xFF111C2D);
  static const Color inkSecondary = Color(0xFF434655);
  static const Color inkMuted = Color(0xFF747686);
  static const Color inkSubtle = Color(0xFF8E8E93);
  static const Color inkDark = Color(0xFF0D0D0D);
  static const Color inkPureBlack = Color(0xFF000000);
  static const Color inkMuted50 = Color(0x803B3B3B);
  static const Color inkMuted30 = Color(0x4D3B3B3B);
  static const Color inkFaint = Color(0xFFC4C5D7);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryMuted = Color(0xFFDBEAFE);
  static const Color onPrimarySoft = Color(0xFFCAD3FF);

  // Semantic & accents
  static const Color accentAmber = Color(0xFFFE932C);
  static const Color accentAmberDark = Color(0xFF904D00);
  static const Color accentAmberInk = Color(0xFF663500);
  static const Color accentGold = Color(0xFFFCD34D);
  static const Color accentPeach = Color(0xFFFFDCC3);
  static const Color accentFoilTop = Color(0xFFFFD97A);
  static const Color accentFoilMid = Color(0xFFF7C244);
  static const Color accentFoilBottom = Color(0xFFC99518);

  static const Color error = Color(0xFFBA1A1A);
  static const Color errorTint = Color(0x66FFDAD6);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color overlayWhite20 = Color(0x33FFFFFF);
  static const Color overlayWhite15 = Color(0x26FFFFFF);
  static const Color overlayWhite10 = Color(0x1AFFFFFF);
  static const Color primaryOverlay10 = Color(0x1A173146);
  static const Color primaryBrightOverlay10 = Color(0x1A173146);
  static const Color badgeTint50 = Color(0x80DEE8FF);
  static const Color surfaceTintStrong50 = Color(0x80E7EEFF);

  // Partner brand circle colors
  static const Color brandJuhayna = Color(0xFFE11D48);
  static const Color brandDomty = Color(0xFF1D4ED8);
  static const Color brandLactel = Color(0xFF059669);
  static const Color brandAlmarai = Color(0xFF064E3B);
  static const Color brandAlmaraiText = Color(0xFFFEF08A);
  static const Color brandPresident = Color(0xFFB45309);
  static const Color brandNestle = Color(0xFF0284C7);

  // Auth & Onboarding Figma palette
  static const Color authGreen500 = Color(0xFF012E45);
  static const Color authGreen400 = Color(0xFF34586A);
  static const Color authGreen300 = Color(0xFF557382);
  static const Color authGreen200 = Color(0xFF8A9FA9);
  static const Color authGreen200Bg = Color(0x338A9FA9);
  static const Color authGreen100 = Color(0xFFB0BEC5);
  static const Color authGreen100Bg = Color(0x33B0BEC5);
  static const Color authGreen50 = Color(0xFFE6EAEC);
  static const Color authNeutral800 = Color(0xFF172B4D);
  static const Color authNeutralMuted = Color(0xFF7A869A);
  static const Color authForgotRed = Color(0xFFDD1C3C);
  static const Color authCheckError = Color(0xFFCF2D48);

  // Figma Redesign palette tokens
  static const Color figmaBg = Color(0xFFF5F5F5);
  static const Color figmaCardBg = Color(0xFFE6EAEC);
  static const Color figmaInkDeep = Color(0xFF012131);
  static const Color figmaPriceInk = Color(0xFF00131D);
  static const Color figmaOfferPink = Color(0xFFF181A9);
  static const Color figmaOfferBlue = Color(0xFF178ABD);
  static const Color figmaStarYellow = Color(0xFFFFC107);
  static const Color figmaNavGlassLight = Color(0xB8E6EAEC);
  static const Color figmaNavGlassDark = Color(0xCC132234);
  static const Color figmaNavActivePill = Color(0x598A9FA9);
  static const Color figmaSuccessGreen = Color(0xFF22C55E);

  // Semantic status, banner & card tokens
  static const Color dangerCrimson = Color(0xFFB71C1C);
  static const Color dangerLogoutRed = Color(0xFFD92D20);
  static const Color dangerSoftBg = Color(0xFFFDF0F0);
  static const Color dangerInputBg = Color(0xFFFCE8E8);
  static const Color dangerSoftBorder = Color(0xFFF1B8B8);
  static const Color passwordStrongGreen = Color(0xFF2E7D32);
  static const Color passwordGoodLime = Color(0xFF65A30D);
  static const Color radioSuccessGreen = Color(0xFF15803D);
  static const Color emptyFavoriteHeart = Color(0xFFC8C8C8);
  static const Color emptyFavoritePlus = Color(0xFFA0A0A0);
  static const Color visaCardGradientStart = Color(0xFF3E5C6E);
  static const Color visaCardGradientMid = Color(0xFF1A3A4E);
  static const Color visaCardGradientEnd = Color(0xFF28485C);
  static const Color bannerDiscountGold = Color(0xFFE0A839);
  static const Color bannerDiscountNavy = Color(0xFF003581);
  static const Color bannerDiscountAmber = Color(0xFFEB9E12);
}
