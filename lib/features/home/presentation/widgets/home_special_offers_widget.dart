// "Special Offers" 2-up card row with live countdown chip.

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/add_to_cart_button.dart';
import 'package:remas_land/core/widgets/app_badges.dart';
import 'package:remas_land/core/widgets/app_price_text.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

class HomeSpecialOffers extends StatefulWidget {
  const HomeSpecialOffers({
    required this.products,
    required this.onProductTap,
    required this.onAddToCart,
    required this.onViewAll,
    super.key,
  });

  final List<ProductEntity> products;
  final void Function(ProductEntity) onProductTap;
  final void Function(ProductEntity) onAddToCart;
  final VoidCallback onViewAll;

  @override
  State<HomeSpecialOffers> createState() => _HomeSpecialOffersState();
}

class _HomeSpecialOffersState extends State<HomeSpecialOffers> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = AppConstants.specialOffersCountdownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 0) _remainingSeconds--;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _countdownLabel(AppStrings strings) {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return strings.endsInLabel(minutes, seconds);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();

    final strings = context.strings;
    final colors = context.colors;
    final shown = widget.products.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with countdown chip
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Flexible(
                child: Text(
                  strings.specialOffersTitle,
                  style: AppTypography.sectionTitle.copyWith(
                    color: colors.inkPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Countdown chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceTintStrong,
                  borderRadius: AppRadii.radiusPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 12,
                      color: colors.accentPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _countdownLabel(strings),
                      style: AppTypography.overline.copyWith(
                        color: colors.accentPrimary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onViewAll,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.viewAll,
                      style: AppTypography.bodySemiBold.copyWith(
                        color: colors.accentPrimary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.arrow_forward,
                      size: 13,
                      color: colors.accentPrimary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // 2-up product cards
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              for (int index = 0; index < shown.length; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _SpecialOfferCard(
                    product: shown[index],
                    onTap: () => widget.onProductTap(shown[index]),
                    onAdd: () => widget.onAddToCart(shown[index]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecialOfferCard extends StatelessWidget {
  const _SpecialOfferCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isArabic = context.isArabic;
    final badgeText = product.localizedBadgeText(isArabic);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusLg,
          border: context.isDarkMode ? Border.all(color: colors.border) : null,
          boxShadow: colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with optional discount badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadii.lg),
                  ),
                  child: SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: AppProductImage(
                      imagePath: product.imageAsset,
                      fit: BoxFit.cover,
                      fallback: ColoredBox(
                        color: colors.surfaceTint,
                        child: const SizedBox(height: 110),
                      ),
                    ),
                  ),
                ),
                if (badgeText != null)
                  PositionedDirectional(
                    top: AppSpacing.sm,
                    start: AppSpacing.sm,
                    child: AppBadge(
                      label: badgeText,
                      tone: AppBadgeTone.amber,
                      pill: true,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.localizedName(isArabic),
                    style: AppTypography.bodyCompact.copyWith(
                      color: colors.inkPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: AppPriceText(
                          pricePiasters: product.pricePiasters,
                          originalPricePiasters: product.originalPricePiasters,
                          fontSize: 13,
                        ),
                      ),
                      AddToCartButton(onTap: onAdd),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
