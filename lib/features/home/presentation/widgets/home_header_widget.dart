import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/app_brand_header.dart';

/// Sticky Figma Home header rendered as a [SliverPersistentHeader] delegate.
///
/// Matches Figma Home node 48:1921 & 48:1922: location pin left, bell + avatar
/// right, centered Remas Land logo on clean light surface.
class HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  const HomeHeaderDelegate({required this.topPadding});

  final double topPadding;

  static const double _contentHeight = 108;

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
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      color: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      padding: EdgeInsets.only(top: topPadding),
      child: const AppBrandHeader(),
    );
  }
}
