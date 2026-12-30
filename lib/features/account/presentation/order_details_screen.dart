import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/utils/formatters.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/track_order_screen.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';

/// Order Placed / Order Details confirmation screen matching Figma node 240:1849.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({required this.order, super.key});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final totalEgp = (order.totalPiasters / AppConstants.piastersPerEgp)
        .toStringAsFixed(2);

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            children: [
              const AppBrandHeader(showBackButton: true),
              const SizedBox(height: 24),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: isDark
                      ? colors.surfaceTint
                      : AppColors.authGreen100.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isAr ? 'تم تقديم الطلب' : 'Order placed',
                style: AppTypography.sectionTitle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isAr
                    ? 'شكراً لك! نقوم بتجهيز منتجاتك الطازجة الآن.'
                    : 'Thanks! We are packing your dairy now.',
                style: AppTypography.micro.copyWith(
                  fontSize: 11,
                  color: isDark ? colors.inkMuted : AppColors.authGreen300,
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? colors.border
                              : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: isAr ? 'رقم الطلب' : 'Order ID',
                            value: order.orderNumber,
                          ),
                          const _ThinDivider(),
                          _DetailRow(
                            label: isAr ? 'تاريخ الطلب' : 'Order Date',
                            value: AppFormatters.formatDateTime(
                              order.createdAt,
                              isArabic: isAr,
                            ),
                          ),
                          const _ThinDivider(),
                          _DetailRow(
                            label: isAr ? 'المنتجات' : 'Items',
                            value: context.strings.itemsCountLabel(
                              order.items.fold<int>(
                                0,
                                (sum, i) => sum + i.quantity,
                              ),
                            ),
                          ),
                          const _ThinDivider(),
                          _DetailRow(
                            label: isAr ? 'العنوان' : 'Address',
                            value: order.addressSummary,
                            mutedValue: true,
                          ),
                          const _ThinDivider(),
                          _DetailRow(
                            label: isAr ? 'طريقة الدفع' : 'Payment',
                            value: context.strings.localizedPaymentMethod(
                              order.paymentMethod,
                            ),
                          ),
                          const _ThinDivider(),
                          _DetailRow(
                            label: context.strings.totalLabel,
                            value: totalEgp,
                            suffix: context.strings.currencyCode,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TrackOrderScreen(order: order),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isAr ? 'تتبع الطلب' : 'Track Order',
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 15,
                            color: AppColors.figmaBg,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.routeHome),
                      child: Text(
                        isAr ? 'متابعة التسوق' : 'Continue shopping',
                        style: AppTypography.caption.copyWith(
                          fontSize: 12,
                          color: isDark
                              ? colors.inkSecondary
                              : AppColors.authGreen500,
                          decoration: TextDecoration.underline,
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.suffix,
    this.mutedValue = false,
  });

  final String label;
  final String value;
  final String? suffix;
  final bool mutedValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: isDark ? colors.inkMuted : AppColors.authGreen300,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mutedValue
                        ? AppTypography.micro.copyWith(
                            fontSize: 11,
                            color: isDark
                                ? colors.inkSecondary
                                : AppColors.authGreen300,
                          )
                        : AppTypography.bodySemiBold.copyWith(
                            fontSize: 13,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.authGreen500,
                          ),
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
          ),
        ],
      ),
    );
  }
}

class _ThinDivider extends StatelessWidget {
  const _ThinDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: AppColors.authGreen200.withValues(alpha: 0.4),
    );
  }
}
