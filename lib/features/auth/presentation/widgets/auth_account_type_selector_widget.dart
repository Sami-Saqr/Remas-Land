import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';

/// Two-card Customer / Market selector matching Figma Login node 344:2469.
class AuthAccountTypeSelector extends StatelessWidget {
  const AuthAccountTypeSelector({
    required this.selectedType,
    required this.onChanged,
    super.key,
  });

  final UserAccountType selectedType;
  final ValueChanged<UserAccountType> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Row(
      children: [
        Expanded(
          child: _AccountTypeCard(
            icon: Icons.person_outline_rounded,
            title: strings.accountTypeCustomerTitle,
            subtitle: strings.accountTypeCustomerSubtitle,
            selected: selectedType == UserAccountType.customer,
            onTap: () => onChanged(UserAccountType.customer),
          ),
        ),
        const SizedBox(width: AppSpacing.xxl),
        Expanded(
          child: _AccountTypeCard(
            icon: Icons.storefront_outlined,
            title: strings.accountTypeMarketTitle,
            subtitle: strings.accountTypeMarketSubtitle,
            selected: selectedType == UserAccountType.market,
            onTap: () => onChanged(UserAccountType.market),
          ),
        ),
      ],
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final activeColor = isDark ? colors.inkPrimary : AppColors.authGreen500;
    final inactiveColor = isDark ? colors.inkMuted : AppColors.authGreen200;
    final fg = selected ? activeColor : inactiveColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppConstants.chipAnimationDuration,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withValues(alpha: isDark ? 0.12 : 0.04)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: fg,
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: fg),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 20 / 14,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.micro.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
