/// Checkout confirmation screen displaying order totals, payment method,
/// shipping address, and order submission.
///
/// State: [CartBloc] (cart summary), [AccountBloc] (profile & default address),
/// [OrdersBloc] (order placement lifecycle).
/// Edit payment/address summary cards in `checkout_info_cards_widget.dart`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/cart/presentation/available_cards_screen.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/bloc/orders_bloc.dart';
import 'package:remas_land/features/cart/presentation/widgets/checkout_info_cards_widget.dart';
import 'package:remas_land/features/cart/presentation/widgets/order_summary_row_widget.dart';

/// Submit Order screen matching Figma nodes 214:2940 (Visa) and
/// 268:4201 (Cash on Delivery).
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({
    this.useVisa = false,
    this.cardLast4 = '5434',
    this.cardExpiry = '07/30',
    this.discountPiasters = 0,
    super.key,
  });

  final bool useVisa;
  final String cardLast4;
  final String cardExpiry;
  final int discountPiasters;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final cartState = context.watch<CartBloc>().state;
    final accountState = context.watch<AccountBloc>().state;
    final address = accountState.defaultAddress;
    final addressSummary =
        address?.shortDisplay ?? strings.defaultAddressFallback;
    final profileName =
        accountState.profile?.fullName ?? strings.guestDisplayName;

    return BlocConsumer<OrdersBloc, OrdersState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,
      listener: (context, ordersState) {
        if (ordersState.actionStatus == OrdersActionStatus.placed) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.orderPlacedSuccess)));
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
          backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const AppBrandHeader(showBackButton: true),
                Expanded(
                  child: Builder(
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

                      final subtotal = summary.subtotalPiasters;
                      final total = (subtotal - discountPiasters).clamp(
                        0,
                        subtotal,
                      );

                      String fmt(int piasters) =>
                          (piasters / AppConstants.piastersPerEgp)
                              .toStringAsFixed(2);

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(24, 14, 24, 36),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colors.surface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark
                                    ? colors.border
                                    : AppColors.authGreen200,
                                width: 0.7,
                              ),
                            ),
                            child: Column(
                              children: [
                                OrderSummaryRowWidget(
                                  label: strings.subtotalLabel,
                                  value: fmt(subtotal),
                                  suffix: strings.currencyCode,
                                ),
                                const SizedBox(height: 10),
                                OrderSummaryRowWidget(
                                  label: strings.discountLabel,
                                  value: discountPiasters > 0
                                      ? '-${fmt(discountPiasters)}'
                                      : '0.00',
                                  suffix: strings.currencyCode,
                                ),
                                const SizedBox(height: 10),
                                OrderSummaryRowWidget(
                                  label: isAr ? 'الشحن' : 'Shipping',
                                  value: isAr ? 'مجاني' : 'Free',
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    color: AppColors.authGreen200.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                OrderSummaryRowWidget(
                                  label: strings.totalLabel,
                                  value: fmt(total),
                                  suffix: strings.currencyCode,
                                  isHighlighted: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            isAr
                                ? 'يرجى تأكيد وتقديم طلبك'
                                : 'Please Confirm and submit your order',
                            style: AppTypography.bodySemiBold.copyWith(
                              fontSize: 14,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.inkPureBlack,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isAr
                                ? 'بالضغط على تأكيد الطلب، فإنك توافق على الشروط والأحكام وسياسة الخصوصية'
                                : 'By clicking submit order, you agree to Terms of Use and Privacy Policy',
                            style: AppTypography.micro.copyWith(
                              fontSize: 9.5,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen300,
                            ),
                          ),
                          const SizedBox(height: 14),
                          CheckoutPaymentCardWidget(
                            useVisa: useVisa,
                            cardLast4: cardLast4,
                            cardExpiry: cardExpiry,
                            onEdit: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AvailableCardsScreen(
                                  totalPiasters: total,
                                  discountPiasters: discountPiasters,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          CheckoutAddressCardWidget(
                            profileName: profileName,
                            addressSummary: addressSummary,
                            onEdit: () =>
                                context.push(AppConstants.routeAddresses),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isPlacingOrder
                                  ? null
                                  : () {
                                      context.read<OrdersBloc>().add(
                                        OrderPlaced(
                                          addressSummary: addressSummary,
                                          paymentMethod: useVisa
                                              ? 'Visa **** $cardLast4'
                                              : 'Cash on Delivery',
                                          payWithWallet: false,
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.authGreen500,
                                foregroundColor: AppColors.figmaBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                elevation: 0,
                              ),
                              child: isPlacingOrder
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.figmaBg,
                                      ),
                                    )
                                  : Text(
                                      isAr ? 'تأكيد الطلب' : 'Submit Order',
                                      style: AppTypography.bodySemiBold
                                          .copyWith(
                                            fontSize: 15,
                                            color: AppColors.figmaBg,
                                          ),
                                    ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
