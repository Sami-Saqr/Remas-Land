import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/utils/formatters.dart';
import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/presentation/available_cards_screen.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_item_card_widget.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_payment_option_card_widget.dart';
import 'package:remas_land/features/cart/presentation/widgets/order_summary_row_widget.dart';

/// Filled cart view matching Figma nodes 185:837 (Cash on Delivery) and
/// 268:3898 (Visa).
class CartFilledViewWidget extends StatefulWidget {
  const CartFilledViewWidget({required this.summary, super.key});

  final CartSummaryEntity summary;

  @override
  State<CartFilledViewWidget> createState() => _CartFilledViewWidgetState();
}

class _CartFilledViewWidgetState extends State<CartFilledViewWidget> {
  final _promoController = TextEditingController();
  final _instructionsController = TextEditingController();
  bool _useVisa = false;
  int _discountPiasters = 0;

  @override
  void dispose() {
    _promoController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    if (_promoController.text.trim().isEmpty) return;
    setState(() => _discountPiasters = 500);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.isArabic
              ? 'تم تطبيق الكود: خصم ٥.٠٠ ج.م'
              : 'Promo applied: -5.00 EGP',
        ),
        duration: AppConstants.snackbarShortDuration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final cartBloc = context.read<CartBloc>();

    final subtotal = widget.summary.subtotalPiasters;
    final total = (subtotal - _discountPiasters).clamp(0, subtotal);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        24,
        12,
        24,
        AppSpacing.navBarClearanceLg,
      ),
      children: [
        CartPaymentOptionCardWidget(
          leading: Icon(
            Icons.payments_outlined,
            size: 20,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
          label: strings.paymentCashOnDelivery,
          selected: !_useVisa,
          onTap: () => setState(() => _useVisa = false),
        ),
        const SizedBox(height: 10),
        CartPaymentOptionCardWidget(
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.inkPureBlack,
              borderRadius: BorderRadius.circular(3),
            ),
            child: const Text(
              'VISA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          label: isArabic ? 'فيزا / بطاقة بنكية' : 'Visa',
          selected: _useVisa,
          onTap: () => setState(() => _useVisa = true),
        ),
        const SizedBox(height: 12),
        for (final item in widget.summary.items) ...[
          CartItemCardWidget(
            item: item,
            isArabic: isArabic,
            onRemove: () => cartBloc.add(CartItemRemoved(item.product.id)),
            onDecrement: () => cartBloc.add(
              CartItemQuantityUpdated(item.product.id, item.quantity - 1),
            ),
            onIncrement: () => cartBloc.add(
              CartItemQuantityUpdated(item.product.id, item.quantity + 1),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: isDark ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? colors.border : AppColors.authGreen200,
              width: 0.7,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: TextField(
                    controller: _promoController,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.authGreen500,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: isArabic
                          ? 'أدخل كود الخصم'
                          : 'Enter Promo Code',
                      hintStyle: AppTypography.caption.copyWith(
                        fontSize: 12,
                        color: AppColors.authGreen200,
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _applyPromo,
                child: Container(
                  width: 96,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.authGreen500,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    strings.apply,
                    style: AppTypography.bodySemiBold.copyWith(
                      fontSize: 13,
                      color: AppColors.figmaBg,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OrderSummaryRowWidget(
          label: strings.subtotalLabel,
          value: AppFormatters.formatPiasters(subtotal),
          suffix: strings.currencyCode,
        ),
        const SizedBox(height: 10),
        OrderSummaryRowWidget(
          label: strings.discountLabel,
          value: _discountPiasters > 0
              ? '-${AppFormatters.formatPiasters(_discountPiasters)}'
              : '0.00',
          suffix: strings.currencyCode,
        ),
        const SizedBox(height: 10),
        OrderSummaryRowWidget(
          label: isArabic ? 'الشحن' : 'Shipping',
          value: isArabic ? 'مجاني' : 'Free',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Divider(
            height: 1,
            color: AppColors.authGreen200.withValues(alpha: 0.5),
          ),
        ),
        OrderSummaryRowWidget(
          label: strings.totalLabel,
          value: AppFormatters.formatPiasters(total),
          suffix: strings.currencyCode,
          isHighlighted: true,
        ),
        const SizedBox(height: 18),
        Text(
          isArabic ? 'ملاحظات التوصيل' : 'Instructions',
          style: AppTypography.bodySemiBold.copyWith(
            fontSize: 14,
            color: isDark ? colors.inkPrimary : AppColors.authGreen500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 92,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? colors.border : AppColors.authGreen200,
              width: 0.7,
            ),
          ),
          child: TextField(
            controller: _instructionsController,
            maxLines: 3,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: isArabic
                  ? 'أضف ملاحظاتك للمندوب...'
                  : 'enter your instructions',
              hintStyle: AppTypography.caption.copyWith(
                fontSize: 12,
                color: AppColors.authGreen200,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: SizedBox(
            width: 220,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (_useVisa) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AvailableCardsScreen(
                        totalPiasters: total,
                        discountPiasters: _discountPiasters,
                      ),
                    ),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CheckoutScreen(discountPiasters: _discountPiasters),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.authGreen500,
                foregroundColor: AppColors.figmaBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
                elevation: 0,
              ),
              child: Text(
                strings.goToCheckout,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 14,
                  color: AppColors.figmaBg,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
