/// Market business-type choice screen shown when a user selects "Market"
/// during registration (Figma nodes 450:4335 EN / 505:63227 AR).
///
/// Selecting any business type returns the chosen [MarketBusinessType] to
/// [RegisterScreen] so the user can continue registration normally.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/auth/domain/market_business_type.dart';
import 'package:remas_land/features/auth/presentation/widgets/auth_brand_header_widget.dart';

/// Displays the 6 Market business type choices (Wholesale, Large Cold Store,
/// Mall, Retail Chain, Supermarket, Dairy Shop) in EN/LTR and AR/RTL.
class MarketBusinessTypeScreen extends StatefulWidget {
  const MarketBusinessTypeScreen({this.initialSelection, super.key});

  final MarketBusinessType? initialSelection;

  @override
  State<MarketBusinessTypeScreen> createState() =>
      _MarketBusinessTypeScreenState();
}

class _MarketBusinessTypeScreenState extends State<MarketBusinessTypeScreen> {
  late MarketBusinessType _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection ?? MarketBusinessType.wholesale;
  }

  void _selectAndReturn(MarketBusinessType type) {
    setState(() => _selected = type);
    context.pop(type);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthBrandHeader(),
              const SizedBox(height: AppSpacing.xxl),
              for (final type in MarketBusinessType.values) ...[
                _BusinessTypeOptionCard(
                  type: type,
                  isArabic: isArabic,
                  selected: _selected == type,
                  onTap: () => _selectAndReturn(type),
                ),
                if (type != MarketBusinessType.values.last)
                  const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessTypeOptionCard extends StatelessWidget {
  const _BusinessTypeOptionCard({
    required this.type,
    required this.isArabic,
    required this.selected,
    required this.onTap,
  });

  final MarketBusinessType type;
  final bool isArabic;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => type == MarketBusinessType.wholesale
      ? Icons.groups_outlined
      : Icons.storefront_outlined;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final activeColor = isDark ? colors.inkPrimary : AppColors.figmaPriceInk;
    final inactiveColor = isDark ? colors.inkMuted : AppColors.authGreen100;
    final fg = selected ? activeColor : inactiveColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppConstants.chipAnimationDuration,
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withValues(alpha: isDark ? 0.1 : 0.03)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: fg, width: selected ? 1.2 : 1),
          ),
          child: Row(
            children: [
              Icon(_icon, size: 24, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      type.localizedTitle(isArabic: isArabic),
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 20 / 14,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type.localizedSubtitle(isArabic: isArabic),
                      style: AppTypography.micro.copyWith(
                        fontSize: isArabic ? 10 : 9,
                        fontWeight: FontWeight.w400,
                        height: 1.3,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 24,
                color: fg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
