import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';

/// Expandable order card with status badge, inline items drawer, optional
/// "View details" link (for the latest 3 orders), reorder CTA, and star rating.
class OrderCardWidget extends StatefulWidget {
  const OrderCardWidget({
    required this.order,
    required this.showViewDetails,
    required this.rating,
    required this.onRate,
    required this.onReorder,
    this.onViewDetails,
    super.key,
  });

  final OrderEntity order;
  final bool showViewDetails;
  final int rating;
  final ValueChanged<int> onRate;
  final VoidCallback onReorder;
  final VoidCallback? onViewDetails;

  @override
  State<OrderCardWidget> createState() => _OrderCardWidgetState();
}

class _OrderCardWidgetState extends State<OrderCardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final order = widget.order;
    final totalQuantity =
        order.items.fold<int>(0, (sum, item) => sum + item.quantity);
    final itemCountLabel =
        '$totalQuantity ${totalQuantity == 1 ? 'item' : 'items'}';
    final primaryInk = isDark ? AppColors.darkInkPrimary : AppColors.inkPrimary;
    final secondaryInk =
        isDark ? AppColors.darkInkSecondary : AppColors.inkMuted;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppRadii.radiusLg,
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top status pill + timestamp
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBgColor(order.status, isDark),
                    borderRadius: AppRadii.radiusXs,
                  ),
                  child: Text(
                    _formatStatusLabel(order.status),
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _statusFgColor(order.status, isDark),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _formatShortDateTime(order.createdAt),
                    style: AppTypography.bodyMedium.copyWith(
                      color: secondaryInk,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: borderColor),

          // Main card content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store logo + name + order ID + expandable items toggle
                Row(
                  children: [
                    Container(
                      width: AppSpacing.productThumbMd,
                      height: AppSpacing.productThumbMd,
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceTint
                            : AppColors.surface,
                        borderRadius: AppRadii.radiusMd,
                        border: Border.all(color: borderColor),
                      ),
                      child: Image.asset(
                        AppAssets.remasLogoAr,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.brandName,
                            style: AppTypography.cardTitle.copyWith(
                              fontWeight: FontWeight.w700,
                              color: primaryInk,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Order ID: ${order.orderNumber}',
                            style: AppTypography.caption.copyWith(
                              color: secondaryInk,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    InkWell(
                      onTap: () => setState(() => _expanded = !_expanded),
                      borderRadius: AppRadii.radiusSm,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              itemCountLabel,
                              style: AppTypography.bodyMedium.copyWith(
                                color: secondaryInk,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: AppSpacing.iconSizeLg,
                              color: primaryInk,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Inline expandable items preview
                if (_expanded && order.items.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: AppRadii.radiusSm,
                            child: Container(
                              width: AppSpacing.productThumbSm,
                              height: AppSpacing.productThumbSm,
                              color: isDark
                                  ? AppColors.darkSurfaceTint
                                  : AppColors.surfaceTint,
                              child: AppProductImage(
                                imagePath: item.imageAsset,
                                width: AppSpacing.productThumbSm,
                                height: AppSpacing.productThumbSm,
                                fallbackIconSize: AppSpacing.iconSizeLg,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  style: AppTypography.bodySemiBold.copyWith(
                                    color: primaryInk,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  '${item.quantity}x • ${item.unitLabel}',
                                  style: AppTypography.caption.copyWith(
                                    color: secondaryInk,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${AppStrings.currencyCode} ${(item.unitPricePiasters * item.quantity / AppConstants.piastersPerEgp).toStringAsFixed(2)}',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.lg),

                // Total price + optional View details + Order again pill button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppStrings.currencyCode} ${(order.totalPiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)}',
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 15,
                            color: primaryInk,
                          ),
                        ),
                        if (widget.showViewDetails &&
                            widget.onViewDetails != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          GestureDetector(
                            onTap: widget.onViewDetails,
                            behavior: HitTestBehavior.opaque,
                            child: Text(
                              AppStrings.viewDetails,
                              style: AppTypography.bodySemiBold.copyWith(
                                color: primaryInk,
                                decoration: TextDecoration.underline,
                                decorationColor: primaryInk,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    OutlinedButton(
                      onPressed: widget.onReorder,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryInk,
                        side: BorderSide(color: primaryInk, width: 1.1),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      child: Text(
                        AppStrings.orderAgain,
                        style: AppTypography.bodySemiBold.copyWith(
                          color: primaryInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom interactive rating bar
          Container(
            width: double.infinity,
            color: isDark ? AppColors.darkSurfaceTint : AppColors.scaffoldBg,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.rateLabel,
                  style: AppTypography.bodySemiBold.copyWith(
                    color: primaryInk,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(AppConstants.maxRatingStars, (index) {
                    final star = index + 1;
                    final filled = star <= widget.rating;
                    return InkWell(
                      onTap: () => widget.onRate(star),
                      borderRadius: AppRadii.radiusPill,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: AppSpacing.xxl,
                          color: filled
                              ? AppColors.accentAmber
                              : AppColors.inkFaint,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _statusBgColor(String status, bool isDark) {
    if (isDark) return AppColors.darkSurfaceTint;
    return switch (status) {
      'delivered' => AppColors.surfaceTint,
      'on_the_way' => AppColors.badgeTint,
      'preparing' => AppColors.accentPeach,
      'cancelled' => AppColors.errorTint,
      _ => AppColors.surfaceTint,
    };
  }

  static Color _statusFgColor(String status, bool isDark) {
    if (isDark) return AppColors.darkInkPrimary;
    return switch (status) {
      'delivered' => AppColors.inkSecondary,
      'on_the_way' => AppColors.primary,
      'preparing' => AppColors.accentAmberDark,
      'cancelled' => AppColors.error,
      _ => AppColors.inkSecondary,
    };
  }

  static String _formatStatusLabel(String status) {
    return switch (status) {
      'delivered' => AppStrings.statusDelivered,
      'on_the_way' => AppStrings.statusOnTheWay,
      'preparing' => AppStrings.statusPreparing,
      'cancelled' => AppStrings.statusCancelled,
      _ => status,
    };
  }

  static String _formatShortDateTime(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[dateTime.month - 1];
    final period = dateTime.hour >= 12 ? 'pm' : 'am';
    final hour12 = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$month ${dateTime.day} • $hour12:$minute$period';
  }
}
