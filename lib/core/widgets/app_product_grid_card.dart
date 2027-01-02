import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_product_image.dart';
import 'package:remas_land/core/widgets/fly_to_cart_animator.dart';
import 'package:remas_land/features/catalog/domain/product_entity.dart';

/// Compact 2-column product card shared by Search and Categories grids.
class AppProductGridCard extends StatelessWidget {
  const AppProductGridCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    super.key,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;
    final priceText =
        '${(product.pricePiasters / AppConstants.piastersPerEgp).toStringAsFixed(2)} ${context.strings.currencyCode}';
    final description = product.localizedDescription(isArabic);
    final imageKey = GlobalKey();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : AppColors.figmaCardBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            ClipRRect(
              key: imageKey,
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
                color: isDark ? colors.inkPrimary : AppColors.authGreen500,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                description.isNotEmpty
                    ? description
                    : product.localizedUnitLabel(isArabic),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.micro.copyWith(
                  fontSize: 8.5,
                  color: isDark ? colors.inkMuted : AppColors.authGreen500,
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
                    color: isDark ? colors.inkPrimary : AppColors.figmaPriceInk,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    FlyToCartAnimator.fly(
                      context,
                      imageAsset: product.imageAsset,
                      sourceKey: imageKey,
                    );
                    onAddToCart();
                  },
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
  }
}
