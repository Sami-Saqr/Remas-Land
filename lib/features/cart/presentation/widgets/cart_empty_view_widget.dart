import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/catalog/presentation/catalog_provider.dart';

/// Empty cart view with SVG bag illustration and trending categories rail.
class CartEmptyViewWidget extends ConsumerWidget {
  const CartEmptyViewWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xxl,
        AppSpacing.lg,
        120,
      ),
      children: [
        // Illustration + empty copy
        Center(
          child: SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  AppAssets.emptyCartGlowDecor,
                  width: 140,
                  height: 140,
                ),
                SvgPicture.asset(
                  AppAssets.emptyCartBagSvg,
                  width: 72,
                  height: 72,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text(
          AppStrings.emptyCartTitle,
          style: AppTypography.pageTitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppStrings.emptyCartMessage,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.inkSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: AppPrimaryButton(
            label: AppStrings.exploreProductsCta,
            expanded: false,
            onPressed: () => context.go(AppConstants.routeHome),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),

        // Trending Categories
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                AppStrings.trendingCategoriesTitle,
                style: AppTypography.sectionTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              AppStrings.freshFromFarms,
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        categoriesAsync.when(
          loading: () => const SizedBox(
            height: 110,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (categories) {
            final top = categories.take(6).toList();
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: top.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                final cat = top[index];
                return AppCard(
                  onTap: () => context.push(AppConstants.categoryPath(cat.id)),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceTint,
                            borderRadius: AppRadii.radiusMd,
                          ),
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: Image.asset(
                            cat.imageAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.category_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        cat.name,
                        style: AppTypography.microBold,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
