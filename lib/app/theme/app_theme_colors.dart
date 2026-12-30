import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_colors.dart';
import 'package:remas_land/app/theme/app_shadows.dart';

/// Semantic theme-aware color and shadow tokens for Light and Dark modes.
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceTint,
    required this.surfaceTintStrong,
    required this.inputSurface,
    required this.badgeTint,
    required this.border,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.inkFaint,
    required this.brandPrimary,
    required this.accentPrimary,
    required this.dotInactive,
    required this.error,
    required this.errorTint,
    required this.amberAccent,
    required this.amberText,
    required this.homeDiscoverBg,
    required this.homeOffersBg,
    required this.homeTopRatedBg,
    required this.coverGradientStart,
    required this.coverGradientEnd,
    required this.navBarBg,
    required this.authPrimary,
    required this.authLink,
    required this.authHeading,
    required this.authInputBg,
    required this.authInputBorder,
    required this.authInputFocusedBorder,
    required this.authInputText,
    required this.authSocialBg,
    required this.authSocialBorder,
    required this.authInactiveTab,
    required this.authDotInactive,
    required this.authMutedLink,
    required this.authDangerLink,
    required this.cardShadow,
    required this.softShadow,
    required this.xsShadow,
  });

  final Color scaffoldBg;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceTint;
  final Color surfaceTintStrong;
  final Color inputSurface;
  final Color badgeTint;
  final Color border;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color inkFaint;
  final Color brandPrimary;
  final Color accentPrimary;
  final Color dotInactive;
  final Color error;
  final Color errorTint;
  final Color amberAccent;
  final Color amberText;
  final Color homeDiscoverBg;
  final Color homeOffersBg;
  final Color homeTopRatedBg;
  final Color coverGradientStart;
  final Color coverGradientEnd;
  final Color navBarBg;
  final Color authPrimary;
  final Color authLink;
  final Color authHeading;
  final Color authInputBg;
  final Color authInputBorder;
  final Color authInputFocusedBorder;
  final Color authInputText;
  final Color authSocialBg;
  final Color authSocialBorder;
  final Color authInactiveTab;
  final Color authDotInactive;
  final Color authMutedLink;
  final Color authDangerLink;
  final List<BoxShadow> cardShadow;
  final List<BoxShadow> softShadow;
  final List<BoxShadow> xsShadow;

  static const AppThemeColors light = AppThemeColors(
    scaffoldBg: AppColors.scaffoldBg,
    surface: AppColors.surface,
    surfaceElevated: AppColors.surface,
    surfaceTint: AppColors.surfaceTint,
    surfaceTintStrong: AppColors.surfaceTintStrong,
    inputSurface: AppColors.inputSurface,
    badgeTint: AppColors.badgeTint,
    border: AppColors.borderLight,
    inkPrimary: AppColors.inkPrimary,
    inkSecondary: AppColors.inkSecondary,
    inkMuted: AppColors.inkMuted,
    inkFaint: AppColors.inkFaint,
    brandPrimary: AppColors.primary,
    accentPrimary: AppColors.primary,
    dotInactive: AppColors.dotInactive,
    error: AppColors.error,
    errorTint: AppColors.errorTint,
    amberAccent: AppColors.accentAmber,
    amberText: AppColors.accentAmberDark,
    homeDiscoverBg: AppColors.homeSectionDiscoverBg,
    homeOffersBg: AppColors.homeSectionOffersBg,
    homeTopRatedBg: AppColors.homeSectionTopRatedBg,
    coverGradientStart: AppColors.coverCardGradientStart,
    coverGradientEnd: AppColors.coverCardGradientEnd,
    navBarBg: AppColors.primary,
    authPrimary: AppColors.authGreen500,
    authLink: AppColors.authGreen500,
    authHeading: AppColors.authNeutral800,
    authInputBg: AppColors.authGreen200Bg,
    authInputBorder: AppColors.authGreen200,
    authInputFocusedBorder: AppColors.authGreen400,
    authInputText: AppColors.authGreen300,
    authSocialBg: AppColors.authGreen100Bg,
    authSocialBorder: AppColors.authGreen100,
    authInactiveTab: AppColors.authGreen100,
    authDotInactive: AppColors.authGreen50,
    authMutedLink: AppColors.authNeutralMuted,
    authDangerLink: AppColors.authForgotRed,
    cardShadow: AppShadows.shadowCard,
    softShadow: AppShadows.shadowSoftCard,
    xsShadow: AppShadows.shadowXs,
  );

  static const AppThemeColors dark = AppThemeColors(
    scaffoldBg: AppColors.darkScaffoldBg,
    surface: AppColors.darkSurface,
    surfaceElevated: Color(0xFF172A40),
    surfaceTint: AppColors.darkSurfaceTint,
    surfaceTintStrong: Color(0xFF223852),
    inputSurface: Color(0xFF182B40),
    badgeTint: Color(0xFF1E344D),
    border: AppColors.darkBorder,
    inkPrimary: AppColors.darkInkPrimary,
    inkSecondary: AppColors.darkInkSecondary,
    inkMuted: AppColors.darkInkMuted,
    inkFaint: Color(0xFF475569),
    brandPrimary: AppColors.morningPassGradientMid,
    accentPrimary: AppColors.navTeal,
    dotInactive: AppColors.darkBorder,
    error: AppColors.darkError,
    errorTint: AppColors.darkErrorTint,
    amberAccent: AppColors.accentGold,
    amberText: AppColors.accentGold,
    homeDiscoverBg: AppColors.darkHomeSectionDiscoverBg,
    homeOffersBg: AppColors.darkHomeSectionOffersBg,
    homeTopRatedBg: AppColors.darkHomeSectionTopRatedBg,
    coverGradientStart: AppColors.darkCoverCardGradientStart,
    coverGradientEnd: AppColors.darkCoverCardGradientEnd,
    navBarBg: AppColors.darkNavBg,
    authPrimary: AppColors.morningPassGradientMid,
    authLink: AppColors.navTeal,
    authHeading: AppColors.darkInkPrimary,
    authInputBg: Color(0xFF182B40),
    authInputBorder: AppColors.darkBorder,
    authInputFocusedBorder: AppColors.navTeal,
    authInputText: AppColors.darkInkSecondary,
    authSocialBg: AppColors.darkSurfaceTint,
    authSocialBorder: AppColors.darkBorder,
    authInactiveTab: AppColors.darkInkMuted,
    authDotInactive: AppColors.darkBorder,
    authMutedLink: AppColors.darkInkMuted,
    authDangerLink: AppColors.darkError,
    cardShadow: [
      BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 4)),
    ],
    softShadow: [
      BoxShadow(color: Color(0x2E000000), blurRadius: 8, offset: Offset(0, 2)),
    ],
    xsShadow: [
      BoxShadow(color: Color(0x26000000), blurRadius: 3, offset: Offset(0, 1)),
    ],
  );

  @override
  AppThemeColors copyWith({
    Color? scaffoldBg,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceTint,
    Color? surfaceTintStrong,
    Color? inputSurface,
    Color? badgeTint,
    Color? border,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? inkFaint,
    Color? brandPrimary,
    Color? accentPrimary,
    Color? dotInactive,
    Color? error,
    Color? errorTint,
    Color? amberAccent,
    Color? amberText,
    Color? homeDiscoverBg,
    Color? homeOffersBg,
    Color? homeTopRatedBg,
    Color? coverGradientStart,
    Color? coverGradientEnd,
    Color? navBarBg,
    Color? authPrimary,
    Color? authLink,
    Color? authHeading,
    Color? authInputBg,
    Color? authInputBorder,
    Color? authInputFocusedBorder,
    Color? authInputText,
    Color? authSocialBg,
    Color? authSocialBorder,
    Color? authInactiveTab,
    Color? authDotInactive,
    Color? authMutedLink,
    Color? authDangerLink,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? softShadow,
    List<BoxShadow>? xsShadow,
  }) {
    return AppThemeColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      surfaceTintStrong: surfaceTintStrong ?? this.surfaceTintStrong,
      inputSurface: inputSurface ?? this.inputSurface,
      badgeTint: badgeTint ?? this.badgeTint,
      border: border ?? this.border,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      dotInactive: dotInactive ?? this.dotInactive,
      error: error ?? this.error,
      errorTint: errorTint ?? this.errorTint,
      amberAccent: amberAccent ?? this.amberAccent,
      amberText: amberText ?? this.amberText,
      homeDiscoverBg: homeDiscoverBg ?? this.homeDiscoverBg,
      homeOffersBg: homeOffersBg ?? this.homeOffersBg,
      homeTopRatedBg: homeTopRatedBg ?? this.homeTopRatedBg,
      coverGradientStart: coverGradientStart ?? this.coverGradientStart,
      coverGradientEnd: coverGradientEnd ?? this.coverGradientEnd,
      navBarBg: navBarBg ?? this.navBarBg,
      authPrimary: authPrimary ?? this.authPrimary,
      authLink: authLink ?? this.authLink,
      authHeading: authHeading ?? this.authHeading,
      authInputBg: authInputBg ?? this.authInputBg,
      authInputBorder: authInputBorder ?? this.authInputBorder,
      authInputFocusedBorder:
          authInputFocusedBorder ?? this.authInputFocusedBorder,
      authInputText: authInputText ?? this.authInputText,
      authSocialBg: authSocialBg ?? this.authSocialBg,
      authSocialBorder: authSocialBorder ?? this.authSocialBorder,
      authInactiveTab: authInactiveTab ?? this.authInactiveTab,
      authDotInactive: authDotInactive ?? this.authDotInactive,
      authMutedLink: authMutedLink ?? this.authMutedLink,
      authDangerLink: authDangerLink ?? this.authDangerLink,
      cardShadow: cardShadow ?? this.cardShadow,
      softShadow: softShadow ?? this.softShadow,
      xsShadow: xsShadow ?? this.xsShadow,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t)!,
      surfaceTintStrong: Color.lerp(
        surfaceTintStrong,
        other.surfaceTintStrong,
        t,
      )!,
      inputSurface: Color.lerp(inputSurface, other.inputSurface, t)!,
      badgeTint: Color.lerp(badgeTint, other.badgeTint, t)!,
      border: Color.lerp(border, other.border, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      dotInactive: Color.lerp(dotInactive, other.dotInactive, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      amberAccent: Color.lerp(amberAccent, other.amberAccent, t)!,
      amberText: Color.lerp(amberText, other.amberText, t)!,
      homeDiscoverBg: Color.lerp(homeDiscoverBg, other.homeDiscoverBg, t)!,
      homeOffersBg: Color.lerp(homeOffersBg, other.homeOffersBg, t)!,
      homeTopRatedBg: Color.lerp(homeTopRatedBg, other.homeTopRatedBg, t)!,
      coverGradientStart: Color.lerp(
        coverGradientStart,
        other.coverGradientStart,
        t,
      )!,
      coverGradientEnd: Color.lerp(
        coverGradientEnd,
        other.coverGradientEnd,
        t,
      )!,
      navBarBg: Color.lerp(navBarBg, other.navBarBg, t)!,
      authPrimary: Color.lerp(authPrimary, other.authPrimary, t)!,
      authLink: Color.lerp(authLink, other.authLink, t)!,
      authHeading: Color.lerp(authHeading, other.authHeading, t)!,
      authInputBg: Color.lerp(authInputBg, other.authInputBg, t)!,
      authInputBorder: Color.lerp(authInputBorder, other.authInputBorder, t)!,
      authInputFocusedBorder: Color.lerp(
        authInputFocusedBorder,
        other.authInputFocusedBorder,
        t,
      )!,
      authInputText: Color.lerp(authInputText, other.authInputText, t)!,
      authSocialBg: Color.lerp(authSocialBg, other.authSocialBg, t)!,
      authSocialBorder: Color.lerp(
        authSocialBorder,
        other.authSocialBorder,
        t,
      )!,
      authInactiveTab: Color.lerp(authInactiveTab, other.authInactiveTab, t)!,
      authDotInactive: Color.lerp(authDotInactive, other.authDotInactive, t)!,
      authMutedLink: Color.lerp(authMutedLink, other.authMutedLink, t)!,
      authDangerLink: Color.lerp(authDangerLink, other.authDangerLink, t)!,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      softShadow: t < 0.5 ? softShadow : other.softShadow,
      xsShadow: t < 0.5 ? xsShadow : other.xsShadow,
    );
  }
}

/// Convenience accessor for [AppThemeColors] and brightness.
extension AppThemeContextX on BuildContext {
  AppThemeColors get colors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
