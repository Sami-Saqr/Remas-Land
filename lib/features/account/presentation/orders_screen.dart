import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/order_details_screen.dart';
import 'package:remas_land/features/account/presentation/widgets/order_card_widget.dart';
import 'package:remas_land/features/cart/presentation/bloc/orders_bloc.dart';

/// Displays placed orders with filter pills, expandable cards, inline rating,
/// and a full Order Details view available for the latest 3 orders.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final filters = [
      strings.filterAll,
      strings.statusDelivered,
      strings.filterInProgress,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(strings.myOrdersTitle)),
      body: BlocConsumer<OrdersBloc, OrdersState>(
        listenWhen: (previous, current) =>
            previous.actionStatus != current.actionStatus,
        listener: (context, state) {
          if (state.actionStatus == OrdersActionStatus.reordered) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(strings.itemsAddedToCartNotice),
              ),
            );
            context.read<OrdersBloc>().add(const OrdersActionReset());
            context.go(AppConstants.routeCart);
          }
        },
        builder: (context, state) {
          if (state.status == OrdersStatus.error && state.orders.isEmpty) {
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

          // Only the latest orders (sorted newest-first) expose Order Details.
          final recentOrderIds = orders
              .take(AppConstants.recentOrderDetailsLimit)
              .map((order) => order.id)
              .toSet();

          final filteredOrders = orders.where((order) {
            return switch (state.selectedFilter) {
              1 => order.status == 'delivered',
              2 => order.status == 'preparing' || order.status == 'on_the_way',
              _ => true,
            };
          }).toList();

          return Column(
            children: [
              // Filter pill chips
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  itemCount: filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final selected = index == state.selectedFilter;
                    return GestureDetector(
                      onTap: () => context
                          .read<OrdersBloc>()
                          .add(OrdersFilterChanged(index)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.accentPrimary
                              : colors.surface,
                          borderRadius: AppRadii.radiusPill,
                          border: Border.all(
                            color: selected
                                ? AppColors.transparent
                                : colors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          filters[index],
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 13,
                            color: selected
                                ? (context.isDarkMode
                                    ? AppColors.primaryDeep
                                    : AppColors.onPrimary)
                                : colors.inkPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Orders list
              Expanded(
                child: filteredOrders.isEmpty
                    ? AppEmptyView(
                        title: strings.noMatchingOrdersTitle,
                        message: strings.tryAnotherFilterMessage,
                        actionLabel: strings.showAllCta,
                        onAction: () => context
                            .read<OrdersBloc>()
                            .add(const OrdersFilterChanged(0)),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          AppSpacing.xxxl,
                        ),
                        itemCount: filteredOrders.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          final hasDetails = recentOrderIds.contains(order.id);
                          return OrderCardWidget(
                            order: order,
                            showViewDetails: hasDetails,
                            rating: state.ratings[order.id] ?? 0,
                            onRate: (stars) {
                              context
                                  .read<OrdersBloc>()
                                  .add(OrderRated(order.id, stars));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    strings.ratedOrderNotice(
                                      order.orderNumber,
                                      stars,
                                    ),
                                  ),
                                  duration: AppConstants.snackbarShortDuration,
                                ),
                              );
                            },
                            onViewDetails: hasDetails
                                ? () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            OrderDetailsScreen(order: order),
                                      ),
                                    )
                                : null,
                            onReorder: () => context
                                .read<OrdersBloc>()
                                .add(OrderReordered(order)),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
