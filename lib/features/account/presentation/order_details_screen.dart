import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';

/// Detailed receipt view for a recent order showing delivery info, line items,
/// price breakdown, reorder, and help actions.
class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({required this.order, super.key});

  final OrderEntity order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = ref.watch(userProfileProvider).value;
    final primaryInk = isDark ? AppColors.darkInkPrimary : AppColors.inkPrimary;
    final secondaryInk =
        isDark ? AppColors.darkInkSecondary : AppColors.inkSecondary;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Store header block
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceTint
                          : AppColors.surface,
                      borderRadius: AppRadii.radiusMd,
                      border: Border.all(color: dividerColor),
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
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 18,
                            color: primaryInk,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          _formatFullDateTime(order.createdAt),
                          style: AppTypography.bodyMedium.copyWith(
                            color: secondaryInk,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Order ID: ${order.orderNumber}',
                          style: AppTypography.bodyMedium.copyWith(
                            color: secondaryInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: dividerColor),

            // Delivery address block
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 22,
                      color: primaryInk,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery Address',
                          style: AppTypography.cardTitle.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: primaryInk,
                          ),
                        ),
                        if (profile != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            profile.fullName,
                            style: AppTypography.bodyMedium.copyWith(
                              color: secondaryInk,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          order.addressSummary,
                          style: AppTypography.bodyMedium.copyWith(
                            color: secondaryInk,
                          ),
                        ),
                        if (profile != null && profile.phone.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Mobile: ${profile.phone}',
                            style: AppTypography.bodyMedium.copyWith(
                              color: secondaryInk,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: dividerColor),

            // Order summary & items
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.orderSummaryTitle,
                    style: AppTypography.sectionTitle.copyWith(
                      fontSize: 18,
                      color: primaryInk,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.quantity} x ${item.productName}',
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontSize: 15,
                                    color: primaryInk,
                                  ),
                                ),
                                if (item.unitLabel.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 24),
                                    child: Text(
                                      item.unitLabel,
                                      style: AppTypography.caption.copyWith(
                                        color: isDark
                                            ? AppColors.darkInkSecondary
                                            : AppColors.inkMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            _formatEgp(item.unitPricePiasters * item.quantity),
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 15,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: 'Subtotal',
                    value: _formatEgp(order.subtotalPiasters),
                    primaryInk: primaryInk,
                  ),
                  if (order.discountPiasters > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SummaryRow(
                      label: 'Discount',
                      value: _formatEgp(order.discountPiasters),
                      primaryInk: primaryInk,
                      highlighted: true,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: 'Delivery fee',
                    value: _formatEgp(order.deliveryFeePiasters),
                    primaryInk: primaryInk,
                  ),
                  if (order.packagingFeePiasters > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SummaryRow(
                      label: 'Service fee',
                      value: _formatEgp(order.packagingFeePiasters),
                      primaryInk: primaryInk,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: 'Total',
                    value: _formatEgp(order.totalPiasters),
                    primaryInk: primaryInk,
                    isBold: true,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: 'Payment method',
                    value: order.paymentMethod,
                    primaryInk: primaryInk,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: 'Status',
                    value: _formatStatusLabel(order.status),
                    primaryInk: primaryInk,
                  ),
                ],
              ),
            ),

            // Bottom pill action buttons
            Padding(
              padding: AppSpacing.screenHorizontal,
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: AppSpacing.buttonHeightLg,
                    child: OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(ordersRepositoryProvider)
                            .reorder(order);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Items from ${order.orderNumber} added to cart',
                              ),
                            ),
                          );
                          context.go(AppConstants.routeCart);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryInk,
                        side: BorderSide(color: primaryInk, width: 1.1),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        'Order again',
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 15,
                          color: primaryInk,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: AppSpacing.buttonHeightLg,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppConstants.routeHelp),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryInk,
                        side: BorderSide(color: dividerColor),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.headset_mic_outlined, size: 18),
                      label: Text(
                        'Get help',
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 15,
                          color: primaryInk,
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
    );
  }

  static String _formatEgp(int piasters) =>
      '${AppStrings.currencyCode} ${(piasters / 100).toStringAsFixed(2)}';

  static String _formatFullDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  static String _formatStatusLabel(String status) {
    return switch (status) {
      'delivered' => 'Delivered',
      'on_the_way' => 'On the way',
      'preparing' => 'Preparing',
      'cancelled' => 'Cancelled',
      _ => status,
    };
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.primaryInk,
    this.isBold = false,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final Color primaryInk;
  final bool isBold;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final style = (isBold ? AppTypography.bodySemiBold : AppTypography.bodyMedium)
        .copyWith(
      fontSize: 15,
      color: highlighted ? AppColors.inkPrimary : primaryInk,
    );

    Widget wrapHighlight(Widget child) {
      if (!highlighted) return child;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: const BoxDecoration(
          color: AppColors.accentGold,
          borderRadius: AppRadii.radiusXs,
        ),
        child: child,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        wrapHighlight(Text(label, style: style)),
        wrapHighlight(Text(value, style: style)),
      ],
    );
  }
}
