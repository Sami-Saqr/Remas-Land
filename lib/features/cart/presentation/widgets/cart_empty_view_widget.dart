import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Empty cart view with SVG bag illustration and trending categories rail.
class CartEmptyViewWidget extends StatelessWidget {
  const CartEmptyViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final catalogState = context.watch<CatalogBloc>().state;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xxl,
        AppSpacing.lg,
        AppSpacing.navBarClearanceXl,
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
        Builder(
          builder: (context) {
            if ((catalogState.status == CatalogStatus.initial ||
                    catalogState.status == CatalogStatus.loading) &&
                catalogState.categories.isEmpty) {
              return const SizedBox(
                height: 110,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (catalogState.status == CatalogStatus.error &&
                catalogState.categories.isEmpty) {
              return const SizedBox.shrink();
            }

            final topCategories = catalogState.categories.take(6).toList();
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topCategories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                final category = topCategories[index];
                return AppCard(
                  onTap: () =>
                      context.push(AppConstants.categoryPath(category.id)),
                  padding: AppSpacing.cardPaddingSm,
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
                            category.imageAsset,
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
                        category.name,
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
