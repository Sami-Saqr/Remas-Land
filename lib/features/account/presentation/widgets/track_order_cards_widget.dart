import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';
import 'package:remas_land/features/cart/domain/order_status.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// Bordered container shared across sections on [TrackOrderScreen].
class TrackOrderBorderedCard extends StatelessWidget {
  const TrackOrderBorderedCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? colors.border : AppColors.authGreen200,
          width: 0.7,
        ),
      ),
      child: child,
    );
  }
}

/// Vertical delivery progress timeline card shown on [TrackOrderScreen].
class TrackOrderTimelineCard extends StatelessWidget {
  const TrackOrderTimelineCard({
    required this.orderStatus,
    required this.activeStep,
    required this.steps,
    super.key,
  });

  final OrderStatus orderStatus;
  final int activeStep;
  final List<({String title, String time})> steps;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;

    return TrackOrderBorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAr ? 'الحالة' : 'Status',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 13,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.authGreen300,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  orderStatus == OrderStatus.delivered
                      ? (isAr ? 'تم التوصيل' : 'Delivered')
                      : (isAr ? 'في الطريق للتوصيل' : 'Out for Delivery'),
                  style: AppTypography.micro.copyWith(
                    fontSize: 10,
                    color: AppColors.figmaBg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < steps.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= activeStep
                            ? AppColors.authGreen500
                            : Colors.transparent,
                        border: Border.all(
                          color: i <= activeStep
                              ? AppColors.authGreen500
                              : AppColors.authGreen200,
                          width: 1.5,
                        ),
                      ),
                    ),
                    if (i < steps.length - 1)
                      Container(
                        width: 1.5,
                        height: 30,
                        color: i < activeStep
                            ? AppColors.authGreen500
                            : AppColors.authGreen200,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 12.5,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.inkPureBlack,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].time,
                          style: AppTypography.micro.copyWith(
                            fontSize: 10,
                            color: isDark
                                ? colors.inkMuted
                                : AppColors.authGreen300,
                          ),
                        ),
                      ],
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

/// Ordered items & price breakdown card shown on [TrackOrderScreen].
class TrackOrderItemsCard extends StatelessWidget {
  const TrackOrderItemsCard({
    required this.order,
    required this.productsById,
    required this.subtotalText,
    required this.totalText,
    super.key,
  });

  final OrderEntity order;
  final Map<String, ProductEntity> productsById;
  final String subtotalText;
  final String totalText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final currency = context.strings.currencyCode;

    return TrackOrderBorderedCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAr ? 'المنتجات' : 'Items',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 13,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
              Text(
                context.strings.itemsCountLabel(order.items.length),
                style: AppTypography.micro.copyWith(
                  fontSize: 11,
                  color: AppColors.authGreen300,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final item in order.items) ...[
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: AppProductImage(
                      imagePath:
                          productsById[item.productId]?.imageAsset ??
                          AppAssets.prodBuffaloMilk,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.localizedProductName(isAr),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 12.5,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.inkPureBlack,
                        ),
                      ),
                      Text(
                        '${item.localizedUnitLabel(isAr)} • ${isAr ? 'الكمية × ${item.quantity}' : 'qty × ${item.quantity}'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.micro.copyWith(
                          fontSize: 10,
                          color: AppColors.authGreen300,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  (item.unitPricePiasters *
                          item.quantity /
                          AppConstants.piastersPerEgp)
                      .toStringAsFixed(2),
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 12.5,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.authGreen200.withValues(alpha: 0.6),
                width: 0.7,
              ),
            ),
            child: Column(
              children: [
                _MiniSummaryRow(
                  context.strings.subtotalLabel,
                  '$subtotalText $currency',
                ),
                const SizedBox(height: 6),
                _MiniSummaryRow(
                  isAr ? 'الشحن' : 'Shipping',
                  isAr ? 'مجاني' : 'Free',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    height: 1,
                    color: AppColors.authGreen200.withValues(alpha: 0.5),
                  ),
                ),
                _MiniSummaryRow(
                  context.strings.totalLabel,
                  '$totalText $currency',
                  bold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSummaryRow extends StatelessWidget {
  const _MiniSummaryRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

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
            fontSize: 11.5,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            color: isDark ? colors.inkMuted : AppColors.authGreen300,
          ),
        ),
        Text(
          value,
          style: AppTypography.bodySemiBold.copyWith(
            fontSize: bold ? 13 : 12,
            color: isDark ? colors.inkPrimary : AppColors.authGreen500,
          ),
        ),
      ],
    );
  }
}
