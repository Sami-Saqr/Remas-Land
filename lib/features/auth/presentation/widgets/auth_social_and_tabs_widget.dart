import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Mail / Phone underlined tab selector for Login screen.
class AuthChannelTabs extends StatelessWidget {
  const AuthChannelTabs({
    required this.isPhoneSelected,
    required this.onChanged,
    super.key,
  });

  final bool isPhoneSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Row(
      children: [
        Expanded(
          child: _AuthTabItem(
            label: strings.mailTab,
            selected: !isPhoneSelected,
            onTap: () => onChanged(false),
          ),
        ),
        const SizedBox(width: AppSpacing.xxl),
        Expanded(
          child: _AuthTabItem(
            label: strings.phoneTab,
            selected: isPhoneSelected,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    );
  }
}

class _AuthTabItem extends StatelessWidget {
  const _AuthTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.radiusSm,
      child: AnimatedContainer(
        duration: AppConstants.chipAnimationDuration,
        padding: const EdgeInsets.all(AppSpacing.compact),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? colors.authPrimary : colors.authInactiveTab,
              width: selected ? 1.5 : 1,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.cardTitle.copyWith(
            fontWeight: FontWeight.w500,
            color: selected ? colors.authLink : colors.authInactiveTab,
          ),
        ),
      ),
    );
  }
}

/// OR divider line matching Figma Auth spacing.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    return Row(
      children: [
        Expanded(child: Divider(height: 1, color: colors.authSocialBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
          child: Text(
            strings.orUppercase,
            style: AppTypography.caption.copyWith(
              color: colors.authInactiveTab,
            ),
          ),
        ),
        Expanded(child: Divider(height: 1, color: colors.authSocialBorder)),
      ],
    );
  }
}

/// Facebook, Google & optional Apple bordered social buttons matching Figma Auth layout.
class AuthSocialSection extends StatelessWidget {
  const AuthSocialSection({
    required this.onFacebookTap,
    required this.onGoogleTap,
    this.onAppleTap,
    super.key,
  });

  final VoidCallback onFacebookTap;
  final VoidCallback onGoogleTap;
  final VoidCallback? onAppleTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isDark = context.isDarkMode;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AuthSocialButton(
          iconAsset: AppAssets.authFacebook,
          label: strings.continueWithFacebook,
          onTap: onFacebookTap,
        ),
        const SizedBox(height: AppSpacing.xs),
        _AuthSocialButton(
          iconAsset: AppAssets.authGoogle,
          label: strings.continueWithGoogle,
          onTap: onGoogleTap,
        ),
        if (onAppleTap != null) ...[
          const SizedBox(height: AppSpacing.xs),
          _AuthSocialButton(
            iconAsset: AppAssets.authApple,
            label: strings.continueWithApple,
            iconColorFilter: isDark
                ? const ColorFilter.mode(
                    AppColors.darkInkPrimary,
                    BlendMode.srcIn,
                  )
                : null,
            onTap: onAppleTap!,
          ),
        ],
      ],
    );
  }
}

class _AuthSocialButton extends StatelessWidget {
  const _AuthSocialButton({
    required this.iconAsset,
    required this.label,
    required this.onTap,
    this.iconColorFilter,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;
  final ColorFilter? iconColorFilter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.radiusAuthInput,
      child: Container(
        height: AppSpacing.authSocialButtonHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.authSocialBg,
          borderRadius: AppRadii.radiusAuthInput,
          border: Border.all(color: colors.authSocialBorder),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SvgPicture.asset(
                iconAsset,
                width: AppSpacing.authIconSize,
                height: AppSpacing.authIconSize,
                colorFilter: iconColorFilter,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.authIconSize + AppSpacing.sm,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  height: 14 / 12,
                  color: colors.authInputText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
