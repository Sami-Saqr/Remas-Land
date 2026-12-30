import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Selected payment method summary card displayed on [CheckoutScreen].
class CheckoutPaymentCardWidget extends StatelessWidget {
  const CheckoutPaymentCardWidget({
    required this.useVisa,
    required this.cardLast4,
    required this.cardExpiry,
    required this.onEdit,
    super.key,
  });

  final bool useVisa;
  final String cardLast4;
  final String cardExpiry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'طريقة الدفع' : 'Payment',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: isDark ? colors.inkMuted : AppColors.authGreen300,
                ),
              ),
              GestureDetector(
                onTap: onEdit,
                child: Text(
                  isArabic ? 'تعديل' : 'Edit',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 12,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (useVisa)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.inkPureBlack,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const Text(
                    'VISA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '**** **** **** $cardLast4',
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 13,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.authGreen500,
                    ),
                  ),
                ),
                Text(
                  cardExpiry,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.authGreen200,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 20,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
                const SizedBox(width: 10),
                Text(
                  context.strings.paymentCashOnDelivery,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Shipping address summary card displayed on [CheckoutScreen].
class CheckoutAddressCardWidget extends StatelessWidget {
  const CheckoutAddressCardWidget({
    required this.profileName,
    required this.addressSummary,
    required this.onEdit,
    super.key,
  });

  final String profileName;
  final String addressSummary;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'عنوان التوصيل' : 'Shipping Address',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: isDark ? colors.inkMuted : AppColors.authGreen300,
                ),
              ),
              GestureDetector(
                onTap: onEdit,
                child: Text(
                  isArabic ? 'تعديل' : 'Edit',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 12,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'الاسم' : 'Name',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.authGreen300,
                ),
              ),
              Text(
                profileName,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 13,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'الشارع' : 'Street',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.authGreen300,
                ),
              ),
              Flexible(
                child: Text(
                  addressSummary,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 13,
                    color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
