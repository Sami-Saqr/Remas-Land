import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';
import 'package:remas_land/features/catalog/presentation/catalog_provider.dart';

/// Displays all products the user has marked as favorite.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteProductsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Favorites & Saved Lists'),
      ),
      body: favoritesAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(favoriteProductsProvider),
        ),
        data: (products) {
          if (products.isEmpty) {
            return AppEmptyView(
              title: 'No favorites yet',
              message:
                  'Tap the heart icon on any product to save it here for quick access.',
              actionLabel: 'Browse Products',
              onAction: () => context.go(AppConstants.routeHome),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final product = products[index];
              final egp = (product.pricePiasters / 100).round();

              return AppCard(
                onTap: () => context.push(AppConstants.productPath(product.id)),
                padding: AppSpacing.cardPaddingMd,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadii.radiusMd,
                      child: Image.asset(
                        product.imageAsset,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 72,
                          height: 72,
                          color: isDark
                              ? AppColors.darkSurfaceTint
                              : AppColors.surfaceTint,
                          child: const Icon(Icons.local_grocery_store_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: AppTypography.bodySemiBold,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${product.farmLabel} • ${product.unitLabel}',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$egp EGP',
                            style: AppTypography.bodySemiBold.copyWith(
                              color: isDark
                                  ? AppColors.navTeal
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.favorite,
                            color: AppColors.error,
                          ),
                          onPressed: () => ref
                              .read(catalogRepositoryProvider)
                              .toggleFavorite(product.id),
                        ),
                        AddToCartButton(
                          size: 30,
                          onTap: () async {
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
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
