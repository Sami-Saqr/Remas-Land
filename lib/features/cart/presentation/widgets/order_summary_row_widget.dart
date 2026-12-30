import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Label-value summary row shared by the Cart and Checkout order totals boxes.
class OrderSummaryRowWidget extends StatelessWidget {
  const OrderSummaryRowWidget({
    required this.label,
    required this.value,
    this.suffix,
    this.isHighlighted = false,
    super.key,
  });

  final String label;
  final String value;
  final String? suffix;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            color: isDark ? colors.inkMuted : AppColors.authGreen300,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: isHighlighted ? 14 : 13,
                color: isDark ? colors.inkPrimary : AppColors.authGreen500,
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(width: 3),
              Text(
                suffix!,
                style: AppTypography.micro.copyWith(
                  fontSize: 9,
                  color: AppColors.authGreen300,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
