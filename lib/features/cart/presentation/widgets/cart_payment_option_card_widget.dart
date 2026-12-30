import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Selectable payment method card (Cash on Delivery / Visa) on the Cart screen.
class CartPaymentOptionCardWidget extends StatelessWidget {
  const CartPaymentOptionCardWidget({
    required this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? colors.border : AppColors.authGreen200,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.authGreen200
                      : AppColors.authGreen500,
                  width: 1.5,
                ),
                color: selected ? AppColors.authGreen200Bg : Colors.transparent,
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.authGreen500,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
