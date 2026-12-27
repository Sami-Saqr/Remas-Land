import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_colors.dart';
import 'package:remas_land/app/theme/app_radii.dart';
import 'package:remas_land/app/theme/app_theme_colors.dart';
import 'package:remas_land/app/theme/app_typography.dart';
import 'package:remas_land/core/widgets/app_header_shape.dart';

export 'app_colors.dart';
export 'app_radii.dart';
export 'app_shadows.dart';
export 'app_spacing.dart';
export 'app_theme_colors.dart';
export 'app_typography.dart';

/// Application Material 3 light & dark themes built from Figma design tokens.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.surfaceTintStrong,
      onPrimaryContainer: AppColors.primaryDeep,
      secondary: AppColors.primaryBright,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.badgeTint,
      onSecondaryContainer: AppColors.primaryDark,
      tertiary: AppColors.accentAmber,
      onTertiary: AppColors.onPrimary,
      tertiaryContainer: AppColors.accentPeach,
      onTertiaryContainer: AppColors.accentAmberDark,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.errorTint,
      onErrorContainer: AppColors.error,
      surface: AppColors.surface,
      onSurface: AppColors.inkPrimary,
      surfaceContainerHighest: AppColors.surfaceTint,
      onSurfaceVariant: AppColors.inkSecondary,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.surfaceTintStrong,
      shadow: Color(0x1A000000),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      extensions: const [AppThemeColors.light],
      fontFamily: AppTypography.fontPrimary,
      fontFamilyFallback: AppTypography.fontFallbacks,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
      dividerColor: AppColors.borderLight,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
      ),
      textTheme: ThemeData.light().textTheme.apply(
            fontFamily: AppTypography.fontPrimary,
            fontFamilyFallback: AppTypography.fontFallbacks,
            bodyColor: AppColors.inkPrimary,
            displayColor: AppColors.inkPrimary,
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 2,
        scrolledUnderElevation: 2,
        shadowColor: colorScheme.shadow,
        toolbarHeight: kToolbarHeight + 17,
        shape: const AppHeaderWaveBorder(),
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimary,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.radiusLg),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.inkPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 14,
          color: AppColors.inkSecondary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.inkPrimary,
        contentTextStyle: TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.onPrimary,
        ),
      ),
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.navTeal,
      onPrimary: AppColors.primaryDeep,
      primaryContainer: AppColors.primary,
      onPrimaryContainer: AppColors.onPrimary,
      secondary: AppColors.navTeal,
      onSecondary: AppColors.primaryDeep,
      secondaryContainer: AppColors.darkSurfaceTint,
      onSecondaryContainer: AppColors.darkInkPrimary,
      tertiary: AppColors.accentAmber,
      onTertiary: AppColors.primaryDeep,
      tertiaryContainer: AppColors.accentAmberDark,
      onTertiaryContainer: AppColors.accentPeach,
      error: AppColors.darkError,
      onError: AppColors.primaryDeep,
      errorContainer: AppColors.darkErrorTint,
      onErrorContainer: AppColors.darkError,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkInkPrimary,
      surfaceContainerHighest: AppColors.darkSurfaceTint,
      onSurfaceVariant: AppColors.darkInkSecondary,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkSurfaceTint,
      shadow: Color(0x40000000),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      extensions: const [AppThemeColors.dark],
      fontFamily: AppTypography.fontPrimary,
      fontFamilyFallback: AppTypography.fontFallbacks,
      scaffoldBackgroundColor: AppColors.darkScaffoldBg,
      dividerColor: AppColors.darkBorder,
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.darkInkPrimary),
      textTheme: ThemeData.dark().textTheme.apply(
            fontFamily: AppTypography.fontPrimary,
            fontFamilyFallback: AppTypography.fontFallbacks,
            bodyColor: AppColors.darkInkPrimary,
            displayColor: AppColors.darkInkPrimary,
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkNavBg,
        foregroundColor: AppColors.onPrimary,
        elevation: 2,
        scrolledUnderElevation: 2,
        shadowColor: colorScheme.shadow,
        toolbarHeight: kToolbarHeight + 17,
        shape: const AppHeaderWaveBorder(),
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimary,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.radiusLg),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkInkPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 14,
          color: AppColors.darkInkSecondary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurface,
        modalBackgroundColor: AppColors.darkSurface,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.darkInkSecondary,
        textColor: AppColors.darkInkPrimary,
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        textColor: AppColors.darkInkPrimary,
        collapsedTextColor: AppColors.darkInkPrimary,
        iconColor: AppColors.navTeal,
        collapsedIconColor: AppColors.darkInkSecondary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryDeep;
          }
          return AppColors.darkInkSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.navTeal;
          }
          return AppColors.darkSurfaceTint;
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.navTeal;
            }
            return AppColors.darkSurfaceTint;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryDeep;
            }
            return AppColors.darkInkPrimary;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.darkBorder),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurfaceTint,
        selectedColor: AppColors.navTeal,
        labelStyle: AppTypography.chipLabel.copyWith(
          color: AppColors.darkInkPrimary,
        ),
        side: const BorderSide(color: AppColors.darkBorder),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: AppColors.darkInkMuted),
        labelStyle: TextStyle(color: AppColors.darkInkSecondary),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkSurfaceTint,
        contentTextStyle: TextStyle(
          fontFamily: AppTypography.fontPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.darkInkPrimary,
        ),
      ),
    );
  }
}
