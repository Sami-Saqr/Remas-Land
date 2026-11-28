import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';
import 'package:remas_land/features/catalog/presentation/catalog_provider.dart';

/// Product detail screen with image, description, favorite/share,
/// weight selector, count stepper, pairing suggestions, and Add to Cart.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  static const List<({String label, double factor})> _weights = [
    (label: '250g', factor: 0.5),
    (label: '500g', factor: 1.0),
    (label: '1kg', factor: 1.85),
    (label: '2kg', factor: 3.5),
  ];

  int _selectedWeightIndex = 1; // 500g default
  int _count = 1;
  bool _adding = false;

  Future<void> _addToCart(ProductEntity product) async {
    setState(() => _adding = true);
    try {
      final repo = ref.read(cartRepositoryProvider);
      for (var i = 0; i < _count; i++) {
        await repo.addOrIncrement(product.id);
      }
      if (mounted) {
        final weightLabel = _weights[_selectedWeightIndex].label;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added $_count × ${product.name} ($weightLabel) to cart',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  void _shareProduct(ProductEntity product) {
    final egp = (product.pricePiasters / 100).round();
    Clipboard.setData(
      ClipboardData(
        text: 'Check out ${product.name} ($egp EGP) on Remas Land!',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Link for ${product.name} copied to share!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productByIdProvider(widget.productId));
    final allProducts = ref.watch(allProductsProvider).value ?? const [];
    final favoriteIds = ref.watch(favoriteIdsProvider).value ?? <String>{};
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Product Details'),
        actions: [
          if (productAsync.value != null) ...[
            IconButton(
              icon: Icon(
                favoriteIds.contains(widget.productId)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: favoriteIds.contains(widget.productId)
                    ? AppColors.error
                    : AppColors.onPrimary,
              ),
              onPressed: () => ref
                  .read(catalogRepositoryProvider)
                  .toggleFavorite(widget.productId),
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () => _shareProduct(productAsync.value!),
            ),
          ],
        ],
      ),
      body: productAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(productByIdProvider(widget.productId)),
        ),
        data: (product) {
          if (product == null) {
            return const AppEmptyView(
              title: 'Product not found',
              message: 'This product may have been removed.',
            );
          }

          final weightFactor = _weights[_selectedWeightIndex].factor;
          final unitPriceEgp =
              ((product.pricePiasters / 100) * weightFactor).round();
          final totalEgp = unitPriceEgp * _count;
          final pairings = allProducts
              .where((p) => p.id != product.id && p.isPairingSuggestion)
              .take(6)
              .toList();
          final fallbackPairings = pairings.isNotEmpty
              ? pairings
              : allProducts.where((p) => p.id != product.id).take(6).toList();

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    // Product image
                    ClipRRect(
                      borderRadius: AppRadii.radiusXl,
                      child: Container(
                        height: 250,
                        width: double.infinity,
                        color: isDark
                            ? AppColors.darkSurfaceTint
                            : AppColors.surfaceTint,
                        child: Image.asset(
                          product.imageAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.local_grocery_store_outlined,
                            size: 56,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Title, farm, rating, price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product.name, style: AppTypography.pageTitle),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${product.farmLabel} • ${product.unitLabel}',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$unitPriceEgp EGP',
                              style: AppTypography.pageTitle.copyWith(
                                color: isDark
                                    ? AppColors.navTeal
                                    : AppColors.primary,
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 15,
                                  color: AppColors.accentAmber,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Description
                    const Text('Description', style: AppTypography.sectionTitle),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      product.description.isNotEmpty
                          ? product.description
                          : product.subtitle,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.inkSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),

                    // Quantity by weight
                    const Text(
                      'Select Weight',
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: List.generate(_weights.length, (i) {
                        final selected = i == _selectedWeightIndex;
                        return ChoiceChip(
                          label: Text(_weights[i].label),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.onPrimary
                                : AppColors.inkPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedWeightIndex = i),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),

                    // Quantity by count
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Quantity (Count)',
                          style: AppTypography.sectionTitle,
                        ),
                        AppQuantityStepper(
                          quantity: _count,
                          onDecrement: () {
                            if (_count > 1) setState(() => _count--);
                          },
                          onIncrement: () => setState(() => _count++),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),

                    // Buy together with
                    if (fallbackPairings.isNotEmpty) ...[
                      const Text(
                        'Frequently Bought Together',
                        style: AppTypography.sectionTitle,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 164,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: fallbackPairings.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = fallbackPairings[index];
                            final itemEgp = (item.pricePiasters / 100).round();
                            return GestureDetector(
                              onTap: () => context.push(
                                AppConstants.productPath(item.id),
                              ),
                              child: Container(
                                width: 136,
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkSurface
                                      : AppColors.surface,
                                  borderRadius: AppRadii.radiusLg,
                                  boxShadow: AppShadows.shadowCard,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: AppRadii.radiusMd,
                                      child: Image.asset(
                                        item.imageAsset,
                                        height: 82,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      item.name,
                                      style: AppTypography.bodySemiBold
                                          .copyWith(fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Spacer(),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '$itemEgp EGP',
                                          style: AppTypography.caption.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        AddToCartButton(
                                          size: 24,
                                          onTap: () async {
                                            await ref
                                                .read(cartRepositoryProvider)
                                                .addOrIncrement(item.id);
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '${item.name} added to cart',
                                                  ),
                                                  duration: const Duration(
                                                    seconds: 1,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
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
                    ],
                  ],
                ),
              ),
              // Sticky Add to Cart bar
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  MediaQuery.paddingOf(context).bottom + AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  boxShadow: AppShadows.shadowHeader,
                ),
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _adding ? null : () => _addToCart(product),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _adding
                          ? 'Adding...'
                          : 'ADD TO CART • $totalEgp EGP',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
