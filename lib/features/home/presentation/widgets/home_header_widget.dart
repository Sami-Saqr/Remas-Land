import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_provider.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';

/// Sticky two-row header rendered as a [SliverPersistentHeader] delegate.
class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  const HomeHeaderDelegate({required this.topPadding});

  final double topPadding;

  static const double _topRowHeight = 58;
  static const double _logoRowHeight = 78;
  static const double _contentHeight = _topRowHeight + _logoRowHeight;

  @override
  double get minExtent => topPadding + _contentHeight;

  @override
  double get maxExtent => topPadding + _contentHeight;

  @override
  bool shouldRebuild(HomeHeaderDelegate oldDelegate) =>
      oldDelegate.topPadding != topPadding;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return _HomeHeaderWidget(topPadding: topPadding);
  }
}

class _HomeHeaderWidget extends ConsumerWidget {
  const _HomeHeaderWidget({required this.topPadding});

  final double topPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressAsync = ref.watch(defaultAddressProvider);
    final avatarAsset = ref.watch(avatarAssetProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String destinationText = addressAsync.when(
      data: (address) => address?.shortDisplay ?? AppStrings.addDestination,
      loading: () => '—',
      error: (_, _) => AppStrings.addDestination,
    );

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        boxShadow: AppShadows.shadowHeader,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top primary (#173146) delivery bar
          Container(
            height: topPadding + HomeHeaderDelegate._topRowHeight,
            color: AppColors.primary,
            padding: EdgeInsets.only(
              top: topPadding,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push(AppConstants.routeAddresses),
                    child: _LocationPill(area: destinationText),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                InkWell(
                  onTap: () => context.push(AppConstants.routePromos),
                  borderRadius: AppRadii.radiusPill,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: SvgPicture.asset(
                        AppAssets.headerBellWhite,
                        width: 16,
                        height: 19,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                GestureDetector(
                  onTap: () => context.go(AppConstants.routeMore),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundImage: AssetImage(avatarAsset),
                  ),
                ),
              ],
            ),
          ),
          // Enlarged Remas Land Arabic calligraphy logo strip
          ClipRect(
            child: Container(
              height: HomeHeaderDelegate._logoRowHeight,
              width: double.infinity,
              color: isDark ? AppColors.darkSurface : AppColors.surface,
              alignment: Alignment.center,
              child: Transform.scale(
                scale: 2.35,
                child: Image.asset(
                  AppAssets.remasLogoAr,
                  height: 62,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPill extends StatelessWidget {
  const _LocationPill({required this.area});

  final String area;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(AppAssets.headerNavArrow, width: 11, height: 11),
        const SizedBox(width: 5),
        Text(
          AppStrings.deliverToLabel,
          style: AppTypography.overline.copyWith(
            color: AppColors.onPrimary,
            fontSize: 10,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            area,
            style: AppTypography.bodySemiBold.copyWith(
              color: AppColors.onPrimary,
              fontSize: 14,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 5),
        SvgPicture.asset(AppAssets.headerChevronWhite, width: 9, height: 6),
      ],
    );
  }
}
