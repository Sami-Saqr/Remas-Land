import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// Horizontal product rail for "Top Rated Items" matching Figma node 2:706.
class HomeProductRailSection extends ConsumerWidget {
  const HomeProductRailSection({
    required this.title,
    required this.products,
    required this.onProductTap,
    required this.onSeeAll,
    this.showOfferBadge = false,
    this.showRating = false,
    super.key,
  });

  final String title;
  final List<ProductEntity> products;
  final void Function(ProductEntity) onProductTap;
  final VoidCallback onSeeAll;
  final bool showOfferBadge;
  final bool showRating;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.screenHorizontal,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.sectionTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkInkPrimary : AppColors.primary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.seeAll,
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        color: const Color(0x803B3B3B),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Color(0x803B3B3B),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 206,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screenHorizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final product = products[index];
              return _RailProductCard(
                product: product,
                onTap: () => onProductTap(product),
                onAddToCart: () async {
                  await ref
                      .read(cartRepositoryProvider)
                      .addOrIncrement(product.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} added to cart'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RailProductCard extends StatelessWidget {
  const _RailProductCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final egp = (product.pricePiasters / 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 158,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppColors.accentAmber,
                ),
                const SizedBox(width: 4),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkInkPrimary
                        : const Color(0xFF0D0D0D),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Center(
              child: SizedBox(
                height: 76,
                child: Image.asset(
                  product.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.local_grocery_store_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                product.name,
                textAlign: TextAlign.center,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkInkPrimary
                      : const Color(0xFF0D0D0D),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Center(
              child: Text(
                product.description.isNotEmpty
                    ? product.description
                    : product.unitLabel,
                textAlign: TextAlign.center,
                style: AppTypography.micro.copyWith(
                  fontSize: 10,
                  color: const Color(0x803B3B3B),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '$egp.',
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navTeal,
                        ),
                      ),
                      TextSpan(
                        text: '00 Eg',
                        style: AppTypography.micro.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navTeal,
                        ),
                      ),
                    ],
                  ),
                ),
                AddToCartButton(
                  onTap: onAddToCart,
                  size: 26,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
