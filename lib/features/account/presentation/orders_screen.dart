import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';

/// Displays recently placed orders with status, items summary, and reorder action.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersListProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('My Orders'),
      ),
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

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final order = orders[index];
              final totalEgp = (order.totalPiasters / 100).round();
              final dateStr =
                  '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}';

              return AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.orderNumber,
                          style: AppTypography.sectionTitle,
                        ),
                        AppBadge(
                          label: order.status.toUpperCase(),
                          tone: order.status == 'delivered'
                              ? AppBadgeTone.softBlue
                              : AppBadgeTone.amber,
                          pill: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$dateStr • ${order.addressSummary}',
                      style: AppTypography.caption,
                    ),
                    const Divider(height: AppSpacing.lg),
                    ...order.items.take(3).map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity}× ${item.productName}',
                                    style: AppTypography.bodyMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${(item.unitPricePiasters * item.quantity / 100).round()} EGP',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ),
                    if (order.items.length > 3)
                      Text(
                        '+ ${order.items.length - 3} more item(s)',
                        style: AppTypography.caption,
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total: $totalEgp EGP',
                          style: AppTypography.bodySemiBold,
                        ),
                        OutlinedButton.icon(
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
                          icon: const Icon(Icons.replay, size: 16),
                          label: const Text('Reorder'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
