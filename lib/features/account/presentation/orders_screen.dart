import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/utils/formatters.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/order_details_screen.dart';
import 'package:remas_land/features/account/presentation/track_order_screen.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';
import 'package:remas_land/features/cart/domain/order_status.dart';
import 'package:remas_land/features/cart/presentation/bloc/orders_bloc.dart';

/// My Orders screen matching Figma node 239:1670.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            Expanded(
              child: BlocConsumer<OrdersBloc, OrdersState>(
                listenWhen: (previous, current) =>
                    previous.actionStatus != current.actionStatus,
                listener: (context, state) {
                  if (state.actionStatus == OrdersActionStatus.reordered) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(strings.itemsAddedToCartNotice)),
                    );
                    context.read<OrdersBloc>().add(const OrdersActionReset());
                    context.go(AppConstants.routeCart);
                  }
                },
                builder: (context, state) {
                  if (state.status == OrdersStatus.error &&
                      state.orders.isEmpty) {
                    return AppErrorView(
                      onRetry: () =>
                          context.read<OrdersBloc>().add(const OrdersStarted()),
                    );
                  }
                  if ((state.status == OrdersStatus.initial ||
                          state.status == OrdersStatus.loading) &&
                      state.orders.isEmpty) {
                    return const AppLoadingView();
                  }

                  final orders = state.orders;
                  if (orders.isEmpty) {
                    return AppEmptyView(
                      title: strings.noOrdersTitle,
                      message: strings.noOrdersMessage,
                      actionLabel: strings.startShoppingCta,
                      onAction: () => context.go(AppConstants.routeHome),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      14,
                      24,
                      AppSpacing.navBarClearanceLg,
                    ),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _OrderSummaryCard(
                        order: order,
                        onTap: () {
                          final screen = index == 0
                              ? OrderDetailsScreen(order: order)
                              : TrackOrderScreen(order: order);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => screen),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.order, required this.onTap});

  final OrderEntity order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final totalEgp = (order.totalPiasters / AppConstants.piastersPerEgp)
        .toStringAsFixed(2);
    final itemCount = order.totalItemCount;

    final (badgeLabel, badgeBg, badgeFg) = switch (order.orderStatus) {
      OrderStatus.delivered => (
        context.strings.statusDelivered,
        AppColors.authGreen500,
        AppColors.figmaBg,
      ),
      OrderStatus.onTheWay => (
        isArabic ? 'في الطريق للتوصيل' : 'Out for Delivery',
        AppColors.authGreen300,
        AppColors.figmaBg,
      ),
      OrderStatus.preparing => (
        isArabic ? 'جارٍ التجهيز' : 'Processing',
        AppColors.authGreen300,
        AppColors.figmaBg,
      ),
      OrderStatus.cancelled => (
        isArabic ? 'قيد التوصيل' : 'In transit',
        AppColors.authGreen100,
        AppColors.authGreen500,
      ),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
                Expanded(
                  child: Text(
                    order.orderNumber,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 14,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 108,
                  height: 24,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeLabel,
                    style: AppTypography.micro.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${AppFormatters.formatDateTime(order.createdAt, isArabic: isArabic)} • ${context.strings.itemsCountLabel(itemCount)}',
                  style: AppTypography.micro.copyWith(
                    fontSize: 10.5,
                    color: isDark ? colors.inkMuted : AppColors.authGreen300,
                  ),
                ),
                Text(
                  '$totalEgp ${context.strings.currencyCode}',
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 13.5,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
