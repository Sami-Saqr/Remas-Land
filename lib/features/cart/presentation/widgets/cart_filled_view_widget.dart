import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/presentation/available_cards_screen.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/checkout_screen.dart';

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

    String fmt(int piasters) =>
        (piasters / AppConstants.piastersPerEgp).toStringAsFixed(2);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        24,
        12,
        24,
        AppSpacing.navBarClearanceLg,
      ),
      children: [
        _PaymentOptionCard(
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
        _PaymentOptionCard(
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
          _CartItemCard(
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
        // Promo code row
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
                      color: isDark ? colors.inkPrimary : AppColors.authGreen500,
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
        _SummaryRow(
          label: strings.subtotalLabel,
          value: fmt(subtotal),
          suffix: strings.currencyCode,
        ),
        const SizedBox(height: 10),
        _SummaryRow(
          label: strings.discountLabel,
          value: _discountPiasters > 0 ? '-${fmt(_discountPiasters)}' : '0.00',
          suffix: strings.currencyCode,
        ),
        const SizedBox(height: 10),
        _SummaryRow(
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
        _SummaryRow(
          label: strings.totalLabel,
          value: fmt(total),
          suffix: strings.currencyCode,
          isTotal: true,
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
                      builder: (_) => CheckoutScreen(
                        discountPiasters: _discountPiasters,
                      ),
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

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? colors.border : AppColors.authGreen200,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.authGreen200
                      : AppColors.authGreen500,
                  width: 1.5,
                ),
                color: selected ? AppColors.authGreen200Bg : Colors.transparent,
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.authGreen500,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.isArabic,
    required this.onRemove,
    required this.onDecrement,
    required this.onIncrement,
  });

  final CartItemEntity item;
  final bool isArabic;
  final VoidCallback onRemove;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final priceText =
        '${(item.product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${context.strings.currencyCode}';
    final desc = item.product.localizedDescription(isArabic);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : AppColors.figmaCardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 68,
              height: 68,
              child: AppProductImage(
                imagePath: item.product.imageAsset,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.product.localizedName(isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 14,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.authGreen500,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onRemove,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc.isNotEmpty
                      ? desc
                      : item.product.localizedUnitLabel(isArabic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.micro.copyWith(
                    fontSize: 9,
                    color: isDark ? colors.inkMuted : AppColors.authGreen500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      priceText,
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 12,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.figmaPriceInk,
                      ),
                    ),
                    Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.authGreen300,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: onDecrement,
                            child: Icon(
                              Icons.remove_rounded,
                              size: 14,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '${item.quantity}',
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? colors.inkPrimary
                                    : AppColors.authGreen500,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: onIncrement,
                            child: Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.suffix,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final String? suffix;
  final bool isTotal;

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
                fontSize: isTotal ? 14 : 13,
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
