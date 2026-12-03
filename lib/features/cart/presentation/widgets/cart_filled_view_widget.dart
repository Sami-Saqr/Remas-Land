import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';

/// Filled cart view with items, pairing suggestions, and order summary.
class CartFilledViewWidget extends ConsumerWidget {
  const CartFilledViewWidget({required this.summary, super.key});

  final CartSummaryEntity summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartRepo = ref.read(cartRepositoryProvider);
    final pairingsAsync = ref.watch(pairingSuggestionsProvider);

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
                decoration: const BoxDecoration(
                  color: AppColors.badgeTint,
                  borderRadius: AppRadii.radiusMd,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppStrings.morningDeliveryActive,
                        style: AppTypography.overline.copyWith(
                          color: AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Text(
                      '${summary.totalUnits} items',
                      style: AppTypography.microBold.copyWith(
                        color: AppColors.primary,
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
                    onIncrement: () => cartRepo.addOrIncrement(item.product.id),
                    onDecrement: () => cartRepo.setQuantity(
                      item.product.id,
                      item.quantity - 1,
                    ),
                    onRemove: () => cartRepo.removeItem(item.product.id),
                  ),
                );
              }),

              // Goes Great With (Pair & Save)
              pairingsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (pairings) {
                  if (pairings.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.goesGreatWithTitle,
                            style: AppTypography.sectionTitle,
                          ),
                          AppBadge(
                            label: AppStrings.pairAndSave,
                            tone: AppBadgeTone.primar,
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
                          itemBuilder: (context, idx) {
                            final prod = pairings[idx];
                            return SizedBox(
                              width: 142,
                              child: AppCard(
                                onTap: () => context.push(
                                  AppConstants.productPath(prod.id),
                                ),
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        decoration: const BoxDecoration(
                                          color: AppColors.surfaceTint,
                                          borderRadius: AppRadii.radiusMd,
                                        ),
                                        child: Image.asset(
                                          prod.imageAsset,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.shopping_bag_outlined,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      prod.name,
                                      style: AppTypography.microBold,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        AppPriceText(
                                          pricePiasters: prod.pricePiasters,
                                          fontSize: 13,
                                        ),
                                        AddToCartButton(
                                          size: 28,
                                          feedbackLabel:
                                              'Added ${prod.name} to cart',
                                          onTap: () =>
                                              cartRepo.addOrIncrement(prod.id),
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
                  );
                },
              ),

              // Order summary card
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
                    _SummaryRow(
                      label: 'Subtotal',
                      pricePiasters: summary.subtotalPiasters,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _SummaryRow(
                      label: 'Delivery Fee',
                      pricePiasters: summary.deliveryFeePiasters,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _SummaryRow(
                      label: 'Cold Packaging',
                      pricePiasters: summary.packagingFeePiasters,
                    ),
                    if (summary.promoDiscountPiasters > 0) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _SummaryRow(
                        label: 'Promo (${summary.appliedPromo?.code ?? ''})',
                        pricePiasters: -summary.promoDiscountPiasters,
                        isDiscount: true,
                      ),
                    ],
                    const Divider(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: AppTypography.cardTitle),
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
    return AppCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadii.radiusMd,
            child: Container(
              width: 68,
              height: 68,
              color: AppColors.surfaceTint,
              child: Image.asset(
                item.product.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.shopping_bag_outlined,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: AppTypography.bodySemiBold,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(item.product.unitLabel, style: AppTypography.caption),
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
                color: AppColors.inkMuted,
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        AppPriceText(
          pricePiasters: pricePiasters,
          fontSize: 14,
          priceColor: isDiscount
              ? AppColors.accentAmberDark
              : AppColors.inkPrimary,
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
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        112,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.shadowNav,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Total', style: AppTypography.caption),
              AppPriceText(pricePiasters: summary.totalPiasters, fontSize: 18),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: AppPrimaryButton(
              label: AppStrings.goToCheckout,
              onPressed: () => context.push(AppConstants.routeCheckout),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryNoteCard extends ConsumerStatefulWidget {
  const _DeliveryNoteCard();

  @override
  ConsumerState<_DeliveryNoteCard> createState() => _DeliveryNoteCardState();
}

class _DeliveryNoteCardState extends ConsumerState<_DeliveryNoteCard> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(cartDeliveryNoteProvider),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryInk = isDark ? AppColors.darkInkPrimary : AppColors.inkPrimary;
    final mutedInk = isDark ? AppColors.darkInkSecondary : AppColors.inkMuted;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderLight;

    return AppCard(
      padding: AppSpacing.cardPaddingLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  AppStrings.orderNoteTitle,
                  style: AppTypography.cardTitle.copyWith(color: primaryInk),
                ),
              ),
              Text(
                AppStrings.orderNoteOptional,
                style: AppTypography.caption.copyWith(color: mutedInk),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            maxLines: 3,
            minLines: 2,
            maxLength: 200,
            textInputAction: TextInputAction.done,
            onChanged: (value) {
              ref.read(cartDeliveryNoteProvider.notifier).setNote(value);
            },
            style: AppTypography.bodyMedium.copyWith(color: primaryInk),
            decoration: InputDecoration(
              hintText: AppStrings.orderNoteHint,
              hintStyle: AppTypography.caption.copyWith(color: mutedInk),
              filled: true,
              fillColor:
                  isDark ? AppColors.darkSurfaceTint : AppColors.surfaceTint,
              contentPadding: const EdgeInsets.all(AppSpacing.md),
              counterStyle: AppTypography.micro.copyWith(color: mutedInk),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadii.radiusMd,
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: AppRadii.radiusMd,
                borderSide: BorderSide(color: AppColors.primary, width: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
