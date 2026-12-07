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
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;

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
        Text(
          strings.emptyCartTitle,
          style: AppTypography.pageTitle.copyWith(color: colors.inkPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.emptyCartMessage,
          style: AppTypography.bodyMedium.copyWith(
            color: colors.inkSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: AppPrimaryButton(
            label: strings.exploreProductsCta,
            expanded: false,
            onPressed: () => context.go(AppConstants.routeHome),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),

        // Trending Categories
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                strings.trendingCategoriesTitle,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.inkPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              strings.freshFromFarms,
              style: AppTypography.caption.copyWith(
                color: colors.accentPrimary,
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
                          decoration: BoxDecoration(
                            color: colors.surfaceTint,
                            borderRadius: AppRadii.radiusMd,
                          ),
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: Image.asset(
                            category.imageAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.category_outlined,
                              color: colors.accentPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        category.localizedName(isArabic),
                        style: AppTypography.microBold.copyWith(
                          color: colors.inkPrimary,
                        ),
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
