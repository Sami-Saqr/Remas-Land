import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Empty cart view matching Figma node 236:1544.
class CartEmptyViewWidget extends StatelessWidget {
  const CartEmptyViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final suggestions = context
        .select((CatalogBloc bloc) => bloc.state.allProducts)
        .take(4)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        24,
        16,
        24,
        AppSpacing.navBarClearanceLg,
      ),
      child: Column(
        children: [
          Image.asset(
            AppAssets.cartEmptyIllustration,
            height: 220,
            cacheWidth: 660,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 210,
            height: 46,
            child: ElevatedButton(
              onPressed: () => context.go(AppConstants.routeHome),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.authGreen500,
                foregroundColor: AppColors.figmaBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
                elevation: 0,
              ),
              child: Text(
                context.strings.exploreProductsCta,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 13,
                  color: AppColors.figmaBg,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isArabic
                ? 'لا يوجد شيء هنا بعد! استكشف منتجاتنا الطازجة.'
                : 'Nothing To Show Yet! Explore Our Products.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySemiBold.copyWith(
              fontSize: 13,
              color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
            ),
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                isArabic ? 'قد يعجبك أيضاً' : 'You Might Like',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 14,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                final product = suggestions[index];
                final priceText =
                    '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${context.strings.currencyCode}';
                final desc = product.localizedDescription(isArabic);

                return GestureDetector(
                  onTap: () =>
                      context.push(AppConstants.productPath(product.id)),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? colors.surface : AppColors.figmaCardBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: AppProductImage(
                              imagePath: product.imageAsset,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.localizedName(isArabic),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 14,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.authGreen500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Text(
                            desc.isNotEmpty
                                ? desc
                                : product.localizedUnitLabel(isArabic),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.micro.copyWith(
                              fontSize: 8.5,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen500,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              priceText,
                              style: AppTypography.micro.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? colors.inkPrimary
                                    : AppColors.figmaPriceInk,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context
                                  .read<CartBloc>()
                                  .add(CartItemAdded(product.id)),
                              child: Container(
                                width: 25,
                                height: 25,
                                decoration: const BoxDecoration(
                                  color: AppColors.authGreen500,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.add_rounded,
                                  size: 15,
                                  color: AppColors.authGreen50,
                                ),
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
          ],
        ],
      ),
    );
  }
}
