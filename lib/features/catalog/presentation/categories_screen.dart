import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_state_views.dart';
import 'package:remas_land/features/catalog/presentation/catalog_provider.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_index_widget.dart';

/// Categories tab screen displaying the same category cards as Home's "الاقسام" section.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkScaffoldBg : AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.navNavy,
        foregroundColor: AppColors.onPrimary,
        title: const Text(AppStrings.categoriesTitleAr),
      ),
      body: categoriesAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(categoriesProvider),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const AppEmptyView();
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              112,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.shopByCategorySubtitle,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkInkSecondary
                        : AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                HomeCategoryGrid(
                  categories: categories,
                  showMoreTile: false,
                  onCategoryTap: (cat) =>
                      context.push(AppConstants.categoryPath(cat.id)),
                  onOffersTap: () =>
                      context.push(AppConstants.categoryPath('offers')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
