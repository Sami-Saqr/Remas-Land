import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/order_details_screen.dart';
import 'package:remas_land/features/account/presentation/widgets/order_card_widget.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';

/// Displays placed orders with filter pills, expandable cards, inline rating,
/// and a full Order Details view available for the latest 3 orders.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  static const List<String> _filters = ['All', 'Delivered', 'In Progress'];

  int _selectedFilter = 0;
  final Map<String, int> _ratings = {};

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: ordersAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(ordersListProvider),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return AppEmptyView(
              title: 'No orders yet',
              message: 'Your recently placed orders will appear here.',
              actionLabel: 'Start Shopping',
              onAction: () => context.go(AppConstants.routeHome),
            );
          }

          // Only the latest 3 orders (sorted newest-first) expose Order Details.
          final recentOrderIds = orders.take(3).map((o) => o.id).toSet();

          final filteredOrders = orders.where((o) {
            return switch (_selectedFilter) {
              1 => o.status == 'delivered',
              2 => o.status == 'preparing' || o.status == 'on_the_way',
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
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final selected = index == _selectedFilter;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFilter = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? (isDark
                                  ? AppColors.navTeal
                                  : AppColors.primary)
                              : (isDark
                                  ? AppColors.darkSurface
                                  : AppColors.surface),
                          borderRadius: AppRadii.radiusPill,
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.borderLight),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _filters[index],
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 13,
                            color: selected
                                ? (isDark
                                    ? AppColors.primaryDeep
                                    : AppColors.onPrimary)
                                : (isDark
                                    ? AppColors.darkInkPrimary
                                    : AppColors.inkPrimary),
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
                        title: 'No matching orders',
                        message: 'Try switching to another filter.',
                        actionLabel: 'Show All',
                        onAction: () => setState(() => _selectedFilter = 0),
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
                            rating: _ratings[order.id] ?? 0,
                            onRate: (stars) {
                              setState(() => _ratings[order.id] = stars);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Rated ${order.orderNumber} $stars/5 stars',
                                  ),
                                  duration: const Duration(seconds: 1),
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
                            onReorder: () async {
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
