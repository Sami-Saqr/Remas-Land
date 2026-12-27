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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(strings.orderPlacedSuccess)),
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
                          onRetry: () => context
                              .read<CartBloc>()
                              .add(const CartStarted()),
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
                      final total = (subtotal - discountPiasters)
                          .clamp(0, subtotal);

                      String fmt(int p) =>
                          (p / AppConstants.piastersPerEgp).toStringAsFixed(2);

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(24, 14, 24, 36),
                        children: [
                          // Summary box
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? colors.surface : Colors.transparent,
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
                                _OrderSummaryRow(
                                  label: strings.subtotalLabel,
                                  value: fmt(subtotal),
                                  suffix: strings.currencyCode,
                                ),
                                const SizedBox(height: 10),
                                _OrderSummaryRow(
                                  label: strings.discountLabel,
                                  value: discountPiasters > 0
                                      ? '-${fmt(discountPiasters)}'
                                      : '0.00',
                                  suffix: strings.currencyCode,
                                ),
                                const SizedBox(height: 10),
                                _OrderSummaryRow(
                                  label: isAr ? 'الشحن' : 'Shipping',
                                  value: isAr ? 'مجاني' : 'Free',
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    color: AppColors.authGreen200
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                _OrderSummaryRow(
                                  label: strings.totalLabel,
                                  value: fmt(total),
                                  suffix: strings.currencyCode,
                                  isBold: true,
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
                          // Payment card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? colors.surface : Colors.transparent,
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
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isAr ? 'طريقة الدفع' : 'Payment',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 12,
                                        color: isDark
                                            ? colors.inkMuted
                                            : AppColors.authGreen300,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => AvailableCardsScreen(
                                            totalPiasters: total,
                                            discountPiasters: discountPiasters,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        isAr ? 'تعديل' : 'Edit',
                                        style: AppTypography.bodySemiBold
                                            .copyWith(
                                          fontSize: 12,
                                          color: isDark
                                              ? colors.inkPrimary
                                              : AppColors.inkPureBlack,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                if (useVisa)
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.inkPureBlack,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                        child: const Text(
                                          'VISA',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '**** **** **** $cardLast4',
                                          style: AppTypography.bodySemiBold
                                              .copyWith(
                                            fontSize: 13,
                                            color: isDark
                                                ? colors.inkPrimary
                                                : AppColors.authGreen500,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        cardExpiry,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 11,
                                          color: AppColors.authGreen200,
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.payments_outlined,
                                        size: 20,
                                        color: isDark
                                            ? colors.inkPrimary
                                            : AppColors.inkPureBlack,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        strings.paymentCashOnDelivery,
                                        style:
                                            AppTypography.bodyMedium.copyWith(
                                          fontSize: 13,
                                          color: isDark
                                              ? colors.inkPrimary
                                              : AppColors.inkPureBlack,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Shipping Address card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? colors.surface : Colors.transparent,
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
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isAr
                                          ? 'عنوان التوصيل'
                                          : 'Shipping Address',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 12,
                                        color: isDark
                                            ? colors.inkMuted
                                            : AppColors.authGreen300,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => context
                                          .push(AppConstants.routeAddresses),
                                      child: Text(
                                        isAr ? 'تعديل' : 'Edit',
                                        style: AppTypography.bodySemiBold
                                            .copyWith(
                                          fontSize: 12,
                                          color: isDark
                                              ? colors.inkPrimary
                                              : AppColors.inkPureBlack,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isAr ? 'الاسم' : 'Name',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 12,
                                        color: AppColors.authGreen300,
                                      ),
                                    ),
                                    Text(
                                      profileName,
                                      style: AppTypography.bodySemiBold
                                          .copyWith(
                                        fontSize: 13,
                                        color: isDark
                                            ? colors.inkPrimary
                                            : AppColors.authGreen500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isAr ? 'الشارع' : 'Street',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 12,
                                        color: AppColors.authGreen300,
                                      ),
                                    ),
                                    Flexible(
                                      child: Text(
                                        addressSummary,
                                        textAlign: TextAlign.end,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodySemiBold
                                            .copyWith(
                                          fontSize: 13,
                                          color: isDark
                                              ? colors.inkPrimary
                                              : AppColors.authGreen500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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

class _OrderSummaryRow extends StatelessWidget {
  const _OrderSummaryRow({
    required this.label,
    required this.value,
    this.suffix,
    this.isBold = false,
  });

  final String label;
  final String value;
  final String? suffix;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            color: isDark ? colors.inkMuted : AppColors.authGreen300,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: AppTypography.bodySemiBold.copyWith(
                fontSize: isBold ? 14 : 13,
                color: isDark ? colors.inkPrimary : AppColors.authGreen500,
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(width: 3),
              Text(
                suffix!,
                style: AppTypography.micro.copyWith(
                  fontSize: 9,
                  color: AppColors.authGreen300,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
