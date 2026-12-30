import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Labeled form input field used on [ContactUsScreen].
class ContactFieldWidget extends StatelessWidget {
  const ContactFieldWidget({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: maxLines > 1 ? 12 : 4,
          ),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : AppColors.figmaCardBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.5,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: AppTypography.caption.copyWith(
                fontSize: 12,
                color: AppColors.authGreen200,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Phone hotline and email contact channels card shown on [ContactUsScreen].
class ContactOtherWaysCardWidget extends StatelessWidget {
  const ContactOtherWaysCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? colors.border : AppColors.authGreen200,
          width: 0.7,
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.authGreen200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phone_outlined,
                    size: 14,
                    color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isAr ? 'اتصل بنا' : 'Call Us',
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.authGreen500,
                    ),
                  ),
                ],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '15446',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 13,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: AppColors.authGreen200.withValues(alpha: 0.5),
          ),
          ListTile(
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                context.strings.emailAddressLabel,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 12.5,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Info@remasland.com',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 12.5,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
