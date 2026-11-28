import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';

/// Checkout screen for confirming delivery address, payment method, and placing an order.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _paymentMethod = 'Cash on Delivery';
  bool _placing = false;

  Future<void> _placeOrder(String addressSummary) async {
    setState(() => _placing = true);
    try {
      await ref.read(ordersRepositoryProvider).placeOrder(
            addressSummary: addressSummary,
            paymentMethod: _paymentMethod,
            payWithWallet: _paymentMethod == 'Remas Wallet',
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully!')),
        );
        context.go(AppConstants.routeOrders);
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(cartSummaryProvider);
    final addressAsync = ref.watch(defaultAddressProvider);
    final addressSummary =
        addressAsync.value?.shortDisplay ?? 'Zamalek, Cairo';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Checkout'),
      ),
      body: summaryAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(cartSummaryProvider),
        ),
        data: (summary) {
          if (summary.items.isEmpty) {
            return AppEmptyView(
              title: 'Your cart is empty',
              message: 'Add fresh dairy items before checking out.',
              actionLabel: 'Explore Products',
              onAction: () => context.go(AppConstants.routeHome),
            );
          }

          final totalEgp = (summary.totalPiasters / 100).round();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                onTap: () => context.push(AppConstants.routeAddresses),
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        color: AppColors.primary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('DELIVERY ADDRESS',
                              style: AppTypography.overline),
                          const SizedBox(height: 2),
                          Text(addressSummary,
                              style: AppTypography.bodySemiBold),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.inkMuted),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text('Payment Method', style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: RadioGroup<String>(
                  groupValue: _paymentMethod,
                  onChanged: (v) {
                    if (v != null) setState(() => _paymentMethod = v);
                  },
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        value: 'Cash on Delivery',
                        title: const Text('Cash on Delivery'),
                        secondary: const Icon(Icons.payments_outlined),
                      ),
                      const Divider(height: 1),
                      RadioListTile<String>(
                        value: 'Credit / Debit Card',
                        title: const Text('Credit / Debit Card'),
                        secondary: const Icon(Icons.credit_card_outlined),
                      ),
                      const Divider(height: 1),
                      RadioListTile<String>(
                        value: 'Remas Wallet',
                        title: const Text('Remas Wallet'),
                        secondary:
                            const Icon(Icons.account_balance_wallet_outlined),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Order Summary',
                        style: AppTypography.sectionTitle),
                    const SizedBox(height: AppSpacing.md),
                    _SummaryLine(
                      label: 'Items (${summary.distinctItemCount})',
                      value: '${(summary.subtotalPiasters / 100).round()} EGP',
                    ),
                    _SummaryLine(
                      label: 'Delivery Fee',
                      value:
                          '${(summary.deliveryFeePiasters / 100).round()} EGP',
                    ),
                    _SummaryLine(
                      label: 'Cold Packaging',
                      value:
                          '${(summary.packagingFeePiasters / 100).round()} EGP',
                    ),
                    const Divider(height: AppSpacing.lg),
                    _SummaryLine(
                      label: 'Total',
                      value: '$totalEgp EGP',
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed:
                      _placing ? null : () => _placeOrder(addressSummary),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _placing
                        ? 'Placing Order...'
                        : 'PLACE ORDER • $totalEgp EGP',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? AppTypography.sectionTitle : AppTypography.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
