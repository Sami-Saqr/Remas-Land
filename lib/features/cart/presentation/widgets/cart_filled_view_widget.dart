import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';

/// Filled cart view with items, pairing suggestions, and order summary.
class CartFilledViewWidget extends StatelessWidget {
  const CartFilledViewWidget({required this.summary, super.key});

  final CartSummaryEntity summary;

  @override
  Widget build(BuildContext context) {
    final cartBloc = context.read<CartBloc>();
    final pairings = context.select(
      (CartBloc bloc) => bloc.state.pairingSuggestions,
    );
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              // Morning delivery banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.badgeTint,
                  borderRadius: AppRadii.radiusMd,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.wb_sunny_outlined,
                      size: 18,
                      color: colors.accentPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        strings.morningDeliveryActive,
                        style: AppTypography.overline.copyWith(
                          color: colors.accentPrimary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Text(
                      strings.itemsCountLabel(summary.totalUnits),
                      style: AppTypography.microBold.copyWith(
                        color: colors.accentPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Cart items list
              ...List.generate(summary.items.length, (index) {
                final item = summary.items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _CartItemTile(
                    item: item,
                    onIncrement: () =>
                        cartBloc.add(CartItemAdded(item.product.id)),
                    onDecrement: () => cartBloc.add(
                      CartItemQuantityUpdated(
                        item.product.id,
                        item.quantity - 1,
                      ),
                    ),
                    onRemove: () =>
                        cartBloc.add(CartItemRemoved(item.product.id)),
                  ),
                );
              }),

              // Goes Great With (Pair & Save)
              if (pairings.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.goesGreatWithTitle,
                          style: AppTypography.sectionTitle.copyWith(
                            color: colors.inkPrimary,
                          ),
                        ),
                        AppBadge(
                          label: strings.pairAndSave,
                          pill: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 176,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: pairings.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final pairingProduct = pairings[index];
                          final pairingName =
                              pairingProduct.localizedName(isArabic);
                          return SizedBox(
                            width: 142,
                            child: AppCard(
                              onTap: () => context.push(
                                AppConstants.productPath(pairingProduct.id),
                              ),
                              padding: AppSpacing.cardPaddingSm,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: colors.surfaceTint,
                                        borderRadius: AppRadii.radiusMd,
                                      ),
                                      child: AppProductImage(
                                        imagePath: pairingProduct.imageAsset,
                                        fallbackIcon:
                                            Icons.shopping_bag_outlined,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    pairingName,
                                    style: AppTypography.microBold.copyWith(
                                      color: colors.inkPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: AppSpacing.xxs),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      AppPriceText(
                                        pricePiasters:
                                            pairingProduct.pricePiasters,
                                        fontSize: 13,
                                      ),
                                      AddToCartButton(
                                        size: AppSpacing.stepperButtonMd,
                                        feedbackLabel: strings
                                            .addedToCartMessage(pairingName),
                                        onTap: () => cartBloc.add(
                                          CartItemAdded(pairingProduct.id),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),

              // Order summary card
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
                    _SummaryRow(
                      label: strings.subtotalLabel,
                      pricePiasters: summary.subtotalPiasters,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _SummaryRow(
                      label: strings.deliveryFeeLabel,
                      pricePiasters: summary.deliveryFeePiasters,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _SummaryRow(
                      label: strings.coldPackagingLabel,
                      pricePiasters: summary.packagingFeePiasters,
                    ),
                    if (summary.promoDiscountPiasters > 0) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _SummaryRow(
                        label: strings.promoLabel(
                          summary.appliedPromo?.code ?? '',
                        ),
                        pricePiasters: -summary.promoDiscountPiasters,
                        isDiscount: true,
                      ),
                    ],
                    const Divider(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.totalLabel,
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.inkPrimary,
                          ),
                        ),
                        AppPriceText(
                          pricePiasters: summary.totalPiasters,
                          fontSize: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _DeliveryNoteCard(),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
        _CartCheckoutFooter(summary: summary),
      ],
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItemEntity item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isArabic = context.isArabic;

    return AppCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadii.radiusMd,
            child: Container(
              width: 68,
              height: 68,
              color: colors.surfaceTint,
              child: AppProductImage(
                imagePath: item.product.imageAsset,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                fallbackIcon: Icons.shopping_bag_outlined,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.localizedName(isArabic),
                  style: AppTypography.bodySemiBold.copyWith(
                    color: colors.inkPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.product.localizedUnitLabel(isArabic),
                  style: AppTypography.caption.copyWith(
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppPriceText(
                  pricePiasters: item.lineTotalPiasters,
                  fontSize: 14,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, size: 18),
                color: colors.inkMuted,
                visualDensity: VisualDensity.compact,
              ),
              AppQuantityStepper(
                quantity: item.quantity,
                onDecrement: onDecrement,
                onIncrement: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.pricePiasters,
    this.isDiscount = false,
  });

  final String label;
  final int pricePiasters;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(color: colors.inkSecondary),
        ),
        AppPriceText(
          pricePiasters: pricePiasters,
          fontSize: 14,
          priceColor: isDiscount ? colors.amberText : colors.inkPrimary,
        ),
      ],
    );
  }
}

class _CartCheckoutFooter extends StatelessWidget {
  const _CartCheckoutFooter({required this.summary});

  final CartSummaryEntity summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.navBarClearanceLg,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: context.isDarkMode
            ? Border(top: BorderSide(color: colors.border))
            : null,
        boxShadow: AppShadows.shadowNav,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.totalLabel,
                style: AppTypography.caption.copyWith(
                  color: colors.inkSecondary,
                ),
              ),
              AppPriceText(pricePiasters: summary.totalPiasters, fontSize: 18),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: AppPrimaryButton(
              label: strings.goToCheckout,
              onPressed: () => context.push(AppConstants.routeCheckout),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryNoteCard extends StatefulWidget {
  const _DeliveryNoteCard();

  @override
  State<_DeliveryNoteCard> createState() => _DeliveryNoteCardState();
}

class _DeliveryNoteCardState extends State<_DeliveryNoteCard> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<CartBloc>().state.deliveryNote,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;

    return AppCard(
      padding: AppSpacing.cardPaddingLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.edit_note_rounded,
                size: 20,
                color: colors.accentPrimary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  strings.orderNoteTitle,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.inkPrimary,
                  ),
                ),
              ),
              Text(
                strings.orderNoteOptional,
                style: AppTypography.caption.copyWith(color: colors.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            maxLines: 3,
            minLines: 2,
            maxLength: AppConstants.maxOrderNoteLength,
            textInputAction: TextInputAction.done,
            onChanged: (value) {
              context.read<CartBloc>().add(CartDeliveryNoteChanged(value));
            },
            style: AppTypography.bodyMedium.copyWith(color: colors.inkPrimary),
            decoration: InputDecoration(
              hintText: strings.orderNoteHint,
              hintStyle: AppTypography.caption.copyWith(color: colors.inkMuted),
              filled: true,
              fillColor: colors.surfaceTint,
              contentPadding: const EdgeInsets.all(AppSpacing.md),
              counterStyle: AppTypography.micro.copyWith(color: colors.inkMuted),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadii.radiusMd,
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadii.radiusMd,
                borderSide: BorderSide(color: colors.accentPrimary, width: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
