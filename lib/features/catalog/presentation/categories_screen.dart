import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_state_views.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/home/presentation/widgets/home_category_index_widget.dart';

/// Categories tab screen displaying the same category cards as Home's "الاقسام" section.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.categoriesTitle),
      ),
      body: BlocBuilder<CatalogBloc, CatalogState>(
        builder: (context, state) {
          if (state.status == CatalogStatus.error &&
              state.categories.isEmpty) {
            return AppErrorView(
              onRetry: () =>
                  context.read<CatalogBloc>().add(const CatalogStarted()),
            );
          }
          if ((state.status == CatalogStatus.initial ||
                  state.status == CatalogStatus.loading) &&
              state.categories.isEmpty) {
            return const AppLoadingView();
          }
          if (state.categories.isEmpty) {
            return const AppEmptyView();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.navBarClearanceLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.shopByCategorySubtitle,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.inkSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                HomeCategoryGrid(
                  categories: state.categories,
                  showMoreTile: false,
                  onCategoryTap: (category) =>
                      context.push(AppConstants.categoryPath(category.id)),
                  onOffersTap: () => context.push(
                    AppConstants.categoryPath(AppConstants.categorySlugOffers),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
