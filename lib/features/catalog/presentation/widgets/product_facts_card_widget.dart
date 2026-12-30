import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Nutrition and storage facts grid displayed on [ProductDetailScreen].
class ProductFactsCardWidget extends StatelessWidget {
  const ProductFactsCardWidget({required this.isArabic, super.key});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final borderColor = isDark ? colors.border : AppColors.authGreen200;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'الدهون' : 'Fat',
                  value: isArabic ? '٣٫٥٪' : '3.5%',
                  dividerColor: borderColor,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'البروتين' : 'Protein',
                  value: isArabic ? '٣٫٢٪' : '3.2%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'التخزين' : 'Storage',
                  value: isArabic ? '٢–٦°م' : '2 - 6 °c',
                  dividerColor: borderColor,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _FactCell(
                  label: isArabic ? 'المنشأ' : 'Origin',
                  value: isArabic ? 'مصر' : 'Egypt',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactCell extends StatelessWidget {
  const _FactCell({
    required this.label,
    required this.value,
    this.dividerColor,
  });

  final String label;
  final String value;
  final Color? dividerColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      padding: dividerColor != null
          ? const EdgeInsetsDirectional.only(end: 12)
          : EdgeInsets.zero,
      decoration: dividerColor != null
          ? BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: dividerColor!, width: 0.5),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.micro.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w400,
              color: isDark ? colors.inkMuted : AppColors.authGreen500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.bodySemiBold.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isDark ? colors.inkPrimary : AppColors.figmaPriceInk,
            ),
          ),
        ],
      ),
    );
  }
}
