import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/available_cards_screen.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';

/// Payment Failed screen matching Figma node 250:2926.
class PaymentFailedScreen extends StatelessWidget {
  const PaymentFailedScreen({
    required this.cardLast4,
    required this.totalPiasters,
    this.discountPiasters = 0,
    super.key,
  });

  final String cardLast4;
  final int totalPiasters;
  final int discountPiasters;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final totalEgp =
        (totalPiasters / AppConstants.piastersPerEgp).toStringAsFixed(2);

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBrandHeader(showBackButton: true),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF0F0),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFF1B8B8),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 22,
                            color: Color(0xFFB71C1C),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAr
                                      ? 'لم تتم عملية الدفع'
                                      : "Payment Didn't Go Through",
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 14,
                                    color: const Color(0xFFB71C1C),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isAr
                                      ? 'رفض البنك البطاقة المنتهية بـ $cardLast4. لم يتم خصم أي مبلغ وتم حفظ سلتك.'
                                      : 'your bank declined the card ending $cardLast4. No money was taken and your cart is saved.',
                                  style: AppTypography.micro.copyWith(
                                    fontSize: 10.5,
                                    color: const Color(0xFFB71C1C),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isAr ? 'ماذا يمكنك أن تفعل؟' : 'What you can do',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 14,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.authGreen500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _RecoveryTile(
                      title: isAr
                          ? 'إعادة المحاولة بنفس البطاقة'
                          : 'Try the same card again',
                      subtitle: isAr
                          ? 'معظم حالات الرفض تكون تحققاً مؤقتاً من البنك'
                          : 'Most Declines are a temporary bank check',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 8),
                    _RecoveryTile(
                      title: isAr
                          ? 'استخدام بطاقة أخرى'
                          : 'Use another card',
                      subtitle: isAr ? 'فيزا أو ماستركارد' : 'visa or master card',
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => AvailableCardsScreen(
                            totalPiasters: totalPiasters,
                            discountPiasters: discountPiasters,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _RecoveryTile(
                      title: isAr
                          ? 'الدفع نقداً عند الاستلام'
                          : 'pay cash on delivery',
                      subtitle: isAr
                          ? 'ادفع للمندوب عند وصول الطلب'
                          : 'pay the driver when the box arrives',
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => CheckoutScreen(
                            discountPiasters: discountPiasters,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? colors.border : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isAr ? 'إجمالي الطلب' : 'Order Total',
                            style: AppTypography.caption.copyWith(
                              fontSize: 12,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen300,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                totalEgp,
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 14,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.authGreen500,
                                ),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                context.strings.currencyCode,
                                style: AppTypography.micro.copyWith(
                                  fontSize: 9,
                                  color: AppColors.authGreen300,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isAr ? 'إعادة المحاولة' : 'Try Again',
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 15,
                            color: AppColors.figmaBg,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.push(AppConstants.routeHelp),
                        child: Text(
                          isAr ? 'تواصل مع الدعم' : 'Contact support',
                          style: AppTypography.caption.copyWith(
                            fontSize: 12,
                            color: isDark
                                ? colors.inkSecondary
                                : AppColors.authGreen500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecoveryTile extends StatelessWidget {
  const _RecoveryTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? colors.border : AppColors.authGreen200,
            width: 0.7,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 13,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.authGreen500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.micro.copyWith(
                      fontSize: 10,
                      color: isDark ? colors.inkMuted : AppColors.authGreen300,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              context.isArabic
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              size: 20,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
          ],
        ),
      ),
    );
  }
}
