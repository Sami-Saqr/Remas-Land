import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_header_shape.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';

/// Sticky two-row header rendered as a [SliverPersistentHeader] delegate.
class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  const HomeHeaderDelegate({required this.topPadding});

  final double topPadding;

  static const double _topRowHeight = 68;
  static const double _logoRowHeight = 82;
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

class _HomeHeaderWidget extends StatelessWidget {
  const _HomeHeaderWidget({required this.topPadding});

  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final accountState = context.watch<AccountBloc>().state;
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final String destinationText = switch (accountState.status) {
      AccountStatus.initial || AccountStatus.loading
          when accountState.defaultAddress == null =>
        AppStrings.placeholderDash,
      _ =>
        accountState.defaultAddress?.shortDisplay ?? strings.addDestination,
    };

    return Material(
      color: colors.surface,
      elevation: 4,
      shadowColor: Theme.of(context).colorScheme.shadow,
      shape: const AppHeaderWaveBorder(waveHeight: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top primary delivery bar with wave bottom edge
          ClipPath(
            clipper: const AppHeaderWaveClipper(),
            child: Container(
              height: topPadding + HomeHeaderDelegate._topRowHeight,
              color: colors.navBarBg,
              padding: EdgeInsets.only(
                top: topPadding,
                bottom: 10,
                left: AppSpacing.lg,
                right: AppSpacing.lg,
              ),
              alignment: AlignmentDirectional.centerStart,
              child: GestureDetector(
                onTap: () => context.push(AppConstants.routeAddresses),
                behavior: HitTestBehavior.opaque,
                child: _LocationPill(area: destinationText),
              ),
            ),
          ),
          // Enlarged Remas Land Arabic calligraphy logo strip
          ClipRect(
            child: Container(
              height: HomeHeaderDelegate._logoRowHeight,
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 8),
              alignment: Alignment.center,
              child: Transform.scale(
                scale: 2.35,
                child: Image.asset(
                  AppAssets.remasLogoAr,
                  height: 62,
                  fit: BoxFit.contain,
                  color: isDark ? AppColors.darkInkPrimary : null,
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
          context.strings.deliverToLabel,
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
