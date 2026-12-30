import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/catalog/domain/category_entity.dart';

/// Horizontal scrollable category thumbnail strip used on [CategoriesScreen].
class CategoryStripWidget extends StatelessWidget {
  const CategoryStripWidget({
    required this.categories,
    required this.activeCategoryId,
    required this.onCategorySelected,
    super.key,
  });

  final List<CategoryEntity> categories;
  final String? activeCategoryId;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Column(
      children: [
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = category.id == activeCategoryId;
              return GestureDetector(
                onTap: () => onCategorySelected(category.id),
                child: SizedBox(
                  width: 68,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.authGreen500
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Opacity(
                          opacity: isSelected ? 1.0 : 0.65,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: SizedBox(
                              width: 50,
                              height: 50,
                              child: AppProductImage(
                                imagePath: category.imageAsset,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        category.localizedName(isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTypography.micro.copyWith(
                          fontSize: 9.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isSelected
                              ? (isDark
                                    ? colors.inkPrimary
                                    : AppColors.inkPureBlack)
                              : AppColors.authGreen300,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Divider(
          height: 1,
          color: AppColors.authGreen200.withValues(alpha: 0.4),
        ),
      ],
    );
  }
}
