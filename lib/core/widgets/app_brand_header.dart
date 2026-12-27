import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/app_avatar_image.dart';

/// Top brand header matching Figma Home (48:1921), Offers (165:2473), and
/// Top Rated Items (165:2757) screens.
///
/// Displays location pin on the left, notification bell + user avatar on the
/// right, and the centered Remas Land Arabic calligraphy logo below.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    this.showBackButton = false,
    this.showLogo = true,
    super.key,
  });

  final bool showBackButton;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final iconColor = isDark
        ? AppColors.darkInkPrimary
        : AppColors.authGreen500;

    return Container(
      width: double.infinity,
      color: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showBackButton) ...[
                    GestureDetector(
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppConstants.routeHome);
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: Icon(
                          context.isArabic
                              ? Icons.chevron_right_rounded
                              : Icons.chevron_left_rounded,
                          size: 26,
                          color: iconColor,
                        ),
                      ),
                    ),
                  ],
                  GestureDetector(
                    onTap: () => context.push(AppConstants.routeAddresses),
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      Icons.location_on_outlined,
                      size: 24,
                      color: iconColor,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => context.push(AppConstants.routeNotifications),
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      Icons.notifications_active_outlined,
                      size: 24,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => context.go(AppConstants.routeMore),
                    child: Builder(
                      builder: (context) {
                        final avatarPath = context.select(
                          (AppSettingsCubit c) => c.state.avatarAsset,
                        );
                        return Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.authGreen200,
                              width: 1.5,
                            ),
                            image: DecorationImage(
                              image: appAvatarImageProvider(avatarPath),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (showLogo) ...[
            const SizedBox(height: 2),
            ClipRect(
              child: SizedBox(
                height: 68,
                width: double.infinity,
                child: Center(
                  child: Transform.scale(
                    scale: 2.99,
                    child: Image.asset(
                      AppAssets.remasLogoAr,
                      height: 64,
                      fit: BoxFit.contain,
                      color: isDark ? AppColors.darkInkPrimary : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
          ],
        ],
      ),
    );
  }
}
