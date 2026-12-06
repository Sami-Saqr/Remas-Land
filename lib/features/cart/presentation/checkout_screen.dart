import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/bloc/orders_bloc.dart';

/// Checkout screen for confirming delivery address, payment method, and placing an order.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _paymentMethod = AppStrings.paymentCashOnDelivery;

  void _placeOrder(String addressSummary) {
    context.read<OrdersBloc>().add(
          OrderPlaced(
            addressSummary: addressSummary,
            paymentMethod: _paymentMethod,
            payWithWallet: _paymentMethod == AppStrings.paymentRemasWallet,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final cartState = context.watch<CartBloc>().state;
    final addressSummary = context.select(
      (AccountBloc bloc) =>
          bloc.state.defaultAddress?.shortDisplay ??
          AppStrings.defaultAddressFallback,
    );

    return BlocConsumer<OrdersBloc, OrdersState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,
      listener: (context, ordersState) {
        if (ordersState.actionStatus == OrdersActionStatus.placed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ordersState.actionMessage ?? AppStrings.orderPlacedSuccess,
              ),
            ),
          );
          context.read<OrdersBloc>().add(const OrdersActionReset());
          context.go(AppConstants.routeOrders);
        } else if (ordersState.actionStatus == OrdersActionStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ordersState.actionMessage ?? AppStrings.orderFailedMessage,
              ),
            ),
          );
          context.read<OrdersBloc>().add(const OrdersActionReset());
        }
      },
      builder: (context, ordersState) {
        final isPlacingOrder =
            ordersState.actionStatus == OrdersActionStatus.submitting;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            title: const Text(AppStrings.checkoutTitle),
          ),
          body: Builder(
            builder: (context) {
              if (cartState.status == CartStatus.error &&
                  cartState.summary == null) {
                return AppErrorView(
                  onRetry: () =>
                      context.read<CartBloc>().add(const CartStarted()),
                );
              }

              final summary = cartState.summary;
              if (summary == null) {
                return const AppLoadingView();
              }

              if (summary.items.isEmpty) {
                return AppEmptyView(
                  title: AppStrings.emptyCartCheckoutTitle,
                  message: AppStrings.emptyCartCheckoutMessage,
                  actionLabel: AppStrings.exploreProductsCta,
                  onAction: () => context.go(AppConstants.routeHome),
                );
              }

              final totalEgp =
                  (summary.totalPiasters / AppConstants.piastersPerEgp).round();
              return ListView(
                padding: AppSpacing.cardPaddingLg,
                children: [
                  AppCard(
                    onTap: () => context.push(AppConstants.routeAddresses),
                    padding: AppSpacing.cardPaddingLg,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                AppStrings.deliveryAddressOverline,
                                style: AppTypography.overline,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                addressSummary,
                                style: AppTypography.bodySemiBold,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.inkMuted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    AppStrings.paymentMethodTitle,
                    style: AppTypography.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: RadioGroup<String>(
                      groupValue: _paymentMethod,
                      onChanged: (selectedMethod) {
                        if (selectedMethod != null) {
                          setState(() => _paymentMethod = selectedMethod);
                        }
                      },
                      child: const Column(
                        children: [
                          RadioListTile<String>(
                            value: AppStrings.paymentCashOnDelivery,
                            title: Text(AppStrings.paymentCashOnDelivery),
                            secondary: Icon(Icons.payments_outlined),
                          ),
                          Divider(height: 1),
                          RadioListTile<String>(
                            value: AppStrings.paymentCreditDebitCard,
                            title: Text(AppStrings.paymentCreditDebitCard),
                            secondary: Icon(Icons.credit_card_outlined),
                          ),
                          Divider(height: 1),
                          RadioListTile<String>(
                            value: AppStrings.paymentRemasWallet,
                            title: Text(AppStrings.paymentRemasWallet),
                            secondary: Icon(
                              Icons.account_balance_wallet_outlined,
                            ),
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
                        const Text(
                          AppStrings.orderSummaryTitle,
                          style: AppTypography.sectionTitle,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SummaryLine(
                          label: 'Items (${summary.distinctItemCount})',
                          value:
                              '${(summary.subtotalPiasters / AppConstants.piastersPerEgp).round()} ${AppStrings.currencyCode}',
                        ),
                        _SummaryLine(
                          label: AppStrings.deliveryFeeLabel,
                          value:
                              '${(summary.deliveryFeePiasters / AppConstants.piastersPerEgp).round()} ${AppStrings.currencyCode}',
                        ),
                        _SummaryLine(
                          label: AppStrings.coldPackagingLabel,
                          value:
                              '${(summary.packagingFeePiasters / AppConstants.piastersPerEgp).round()} ${AppStrings.currencyCode}',
                        ),
                        const Divider(height: AppSpacing.lg),
                        _SummaryLine(
                          label: AppStrings.totalLabel,
                          value: '$totalEgp ${AppStrings.currencyCode}',
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SizedBox(
                    height: AppSpacing.buttonHeightPrimary,
                    child: ElevatedButton(
                      onPressed: isPlacingOrder
                          ? null
                          : () => _placeOrder(addressSummary),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.radiusButton,
                        ),
                      ),
                      child: Text(
                        isPlacingOrder
                            ? AppStrings.placingOrderLabel
                            : 'PLACE ORDER • $totalEgp ${AppStrings.currencyCode}',
                        style: AppTypography.primaryButton,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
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
