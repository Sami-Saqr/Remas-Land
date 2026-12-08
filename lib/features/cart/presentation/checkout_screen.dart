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
  static const String _methodCash = 'Cash on Delivery';
  static const String _methodCard = 'Credit / Debit Card';
  static const String _methodWallet = 'Remas Wallet';

  String _paymentMethod = _methodCash;

  void _placeOrder(String addressSummary) {
    context.read<OrdersBloc>().add(
          OrderPlaced(
            addressSummary: addressSummary,
            paymentMethod: _paymentMethod,
            payWithWallet: _paymentMethod == _methodWallet,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final cartState = context.watch<CartBloc>().state;
    final addressSummary = context.select(
      (AccountBloc bloc) =>
          bloc.state.defaultAddress?.shortDisplay ??
          strings.defaultAddressFallback,
    );

    return BlocConsumer<OrdersBloc, OrdersState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,
      listener: (context, ordersState) {
        if (ordersState.actionStatus == OrdersActionStatus.placed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(strings.orderPlacedSuccess),
            ),
          );
          context.read<OrdersBloc>().add(const OrdersActionReset());
          context.go(AppConstants.routeOrders);
        } else if (ordersState.actionStatus == OrdersActionStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ordersState.actionMessage ?? strings.orderFailedMessage,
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
            backgroundColor: colors.navBarBg,
            foregroundColor: AppColors.onPrimary,
            title: Text(strings.checkoutTitle),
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
                  title: strings.emptyCartCheckoutTitle,
                  message: strings.emptyCartCheckoutMessage,
                  actionLabel: strings.exploreProductsCta,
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
                        Icon(
                          Icons.location_on_outlined,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.deliveryAddressOverline,
                                style: AppTypography.overline.copyWith(
                                  color: colors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                addressSummary,
                                style: AppTypography.bodySemiBold.copyWith(
                                  color: colors.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: colors.inkMuted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    strings.paymentMethodTitle,
                    style: AppTypography.sectionTitle.copyWith(
                      color: colors.inkPrimary,
                    ),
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
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            value: _methodCash,
                            title: Text(strings.paymentCashOnDelivery),
                            secondary: const Icon(Icons.payments_outlined),
                          ),
                          const Divider(height: 1),
                          RadioListTile<String>(
                            value: _methodCard,
                            title: Text(strings.paymentCreditDebitCard),
                            secondary: const Icon(Icons.credit_card_outlined),
                          ),
                          const Divider(height: 1),
                          RadioListTile<String>(
                            value: _methodWallet,
                            title: Text(strings.paymentRemasWallet),
                            secondary: const Icon(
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
                        Text(
                          strings.orderSummaryTitle,
                          style: AppTypography.sectionTitle.copyWith(
                            color: colors.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SummaryLine(
                          label: strings.checkoutItemsCountLabel(
                            summary.distinctItemCount,
                          ),
                          value:
                              '${(summary.subtotalPiasters / AppConstants.piastersPerEgp).round()} ${strings.currencyCode}',
                        ),
                        _SummaryLine(
                          label: strings.deliveryFeeLabel,
                          value:
                              '${(summary.deliveryFeePiasters / AppConstants.piastersPerEgp).round()} ${strings.currencyCode}',
                        ),
                        _SummaryLine(
                          label: strings.coldPackagingLabel,
                          value:
                              '${(summary.packagingFeePiasters / AppConstants.piastersPerEgp).round()} ${strings.currencyCode}',
                        ),
                        const Divider(height: AppSpacing.lg),
                        _SummaryLine(
                          label: strings.totalLabel,
                          value: '$totalEgp ${strings.currencyCode}',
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
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: AppColors.onPrimary,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.radiusButton,
                        ),
                      ),
                      child: Text(
                        isPlacingOrder
                            ? strings.placingOrderLabel
                            : strings.placeOrderWithPrice(
                                '$totalEgp ${strings.currencyCode}',
                              ),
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
    final colors = context.colors;
    final style = (bold ? AppTypography.sectionTitle : AppTypography.bodyMedium)
        .copyWith(color: bold ? colors.inkPrimary : colors.inkSecondary);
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
