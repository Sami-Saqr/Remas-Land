import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';
import 'package:remas_land/features/cart/presentation/bloc/orders_bloc.dart';

/// Detailed receipt view for a recent order showing delivery info, line items,
/// price breakdown, reorder, and help actions.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({required this.order, super.key});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = context.select((AccountBloc bloc) => bloc.state.profile);
    final primaryInk = isDark ? AppColors.darkInkPrimary : AppColors.inkPrimary;
    final secondaryInk =
        isDark ? AppColors.darkInkSecondary : AppColors.inkSecondary;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return BlocListener<OrdersBloc, OrdersState>(
      listenWhen: (prev, curr) => prev.actionStatus != curr.actionStatus,
      listener: (context, state) {
        if (state.actionStatus == OrdersActionStatus.reordered) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Items added to cart'),
            ),
          );
          context.read<OrdersBloc>().add(const OrdersActionReset());
          context.go(AppConstants.routeCart);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.orderDetailsTitle)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Store header block
              Padding(
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: AppSpacing.buttonHeightPrimary,
                      height: AppSpacing.buttonHeightPrimary,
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
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: AppSpacing.iconSizeXl,
                        color: primaryInk,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.deliveryAddressTitle,
                            style: AppTypography.cardTitle.copyWith(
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
                    label: AppStrings.subtotalLabel,
                    value: _formatEgp(order.subtotalPiasters),
                    primaryInk: primaryInk,
                  ),
                  if (order.discountPiasters > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SummaryRow(
                      label: AppStrings.discountLabel,
                      value: _formatEgp(order.discountPiasters),
                      primaryInk: primaryInk,
                      highlighted: true,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: AppStrings.deliveryFeeLabel,
                    value: _formatEgp(order.deliveryFeePiasters),
                    primaryInk: primaryInk,
                  ),
                  if (order.packagingFeePiasters > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SummaryRow(
                      label: AppStrings.serviceFeeLabel,
                      value: _formatEgp(order.packagingFeePiasters),
                      primaryInk: primaryInk,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: AppStrings.totalLabel,
                    value: _formatEgp(order.totalPiasters),
                    primaryInk: primaryInk,
                    isBold: true,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SummaryRow(
                    label: AppStrings.paymentMethodTitle,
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
                      onPressed: () =>
                          context.read<OrdersBloc>().add(OrderReordered(order)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryInk,
                        side: BorderSide(color: primaryInk, width: 1.1),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        AppStrings.orderAgain,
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
                      icon: const Icon(
                        Icons.headset_mic_outlined,
                        size: AppSpacing.iconSizeMd,
                      ),
                      label: Text(
                        AppStrings.getHelp,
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
      ),
    );
  }

  static String _formatEgp(int piasters) =>
      '${AppStrings.currencyCode} ${(piasters / AppConstants.piastersPerEgp).toStringAsFixed(2)}';

  static String _formatFullDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month/${dateTime.year} $hour:$minute';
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
