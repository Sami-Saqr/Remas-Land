import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';

/// Profile & Account hub screen matching Figma nodes 218:3193 (Profile) and
/// 221:5941 (Logout confirmation bottom sheet).
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _showLogoutSheet(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.paddingOf(sheetContext).bottom + 24,
          ),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : AppColors.onPrimary,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.logout_rounded,
                size: 32,
                color: AppColors.authForgotRed,
              ),
              const SizedBox(height: 12),
              Text(
                context.strings.logOut,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 16,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.isArabic
                    ? 'هل أنت متأكد من تسجيل الخروج؟'
                    : 'Are You Sure To Logout?',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: isDark ? colors.inkMuted : AppColors.authGreen300,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final authCubit = context.read<AuthCubit>();
                          final router = GoRouter.of(context);
                          Navigator.of(sheetContext).pop();
                          await authCubit.logout();
                          router.go(AppConstants.routeLogin);
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: Text(
                          context.strings.logOut,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD92D20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.authGreen200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          context.strings.cancel,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.authGreen500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final isAr = context.isArabic;
    final menuItems = [
      _ProfileMenuItem(
        icon: Icons.person_outline_rounded,
        label: isAr ? 'الملف الشخصي' : 'Profile',
        onTap: () => context.push(AppConstants.routeProfile),
      ),
      _ProfileMenuItem(
        icon: Icons.format_list_bulleted_rounded,
        label: isAr ? 'طلباتي' : 'Orders',
        onTap: () => context.push(AppConstants.routeOrders),
      ),
      _ProfileMenuItem(
        icon: Icons.favorite_border_rounded,
        label: isAr ? 'المفضلة' : 'Favorite',
        onTap: () => context.push(AppConstants.routeFavorites),
      ),
      _ProfileMenuItem(
        icon: Icons.settings_outlined,
        label: context.strings.settingsTitle,
        onTap: () => context.push(AppConstants.routeSettings),
      ),
      _ProfileMenuItem(
        icon: Icons.smartphone_outlined,
        label: isAr ? 'تواصل معنا' : 'Contact Us',
        onTap: () => context.push(AppConstants.routeContactUs),
      ),
      _ProfileMenuItem(
        icon: Icons.info_outline_rounded,
        label: isAr ? 'من نحن' : 'About Us',
        onTap: () => context.push(AppConstants.routeAboutUs),
      ),
      _ProfileMenuItem(
        icon: Icons.help_outline_rounded,
        label: isAr ? 'الأسئلة الشائعة' : 'FAQs',
        onTap: () => context.push(AppConstants.routeFaqs),
      ),
      _ProfileMenuItem(
        icon: Icons.assignment_outlined,
        label: isAr ? 'الشروط والأحكام' : 'Terms & Conditions',
        onTap: () => context.push(AppConstants.routeTerms),
      ),
      _ProfileMenuItem(
        icon: Icons.security_outlined,
        label: isAr ? 'سياسة الخصوصية' : 'Privacy Policy',
        onTap: () => context.push(AppConstants.routePrivacy),
      ),
    ];

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  AppSpacing.navBarClearanceLg,
                ),
                children: [
                  // Top Remas Land user card
                  GestureDetector(
                    onTap: () => context.push(AppConstants.routeProfile),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? colors.border
                              : AppColors.authGreen200.withValues(alpha: 0.7),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: appAvatarImageProvider(
                              context.select(
                                (AppSettingsCubit c) => c.state.avatarAsset,
                              ),
                              fallbackAsset: AppAssets.remasCreamy,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final accountState =
                                    context.watch<AccountBloc>().state;
                                final displayName =
                                    accountState.profile?.fullName.trim();
                                final subtitle = accountState.email.isNotEmpty
                                    ? accountState.email
                                    : (accountState.profile?.phone ?? '');
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (displayName != null &&
                                              displayName.isNotEmpty)
                                          ? displayName
                                          : context.strings.brandName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          AppTypography.sectionTitle.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? colors.inkPrimary
                                            : AppColors.inkPureBlack,
                                      ),
                                    ),
                                    if (subtitle.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.micro.copyWith(
                                          fontSize: 11,
                                          color: isDark
                                              ? colors.inkMuted
                                              : AppColors.authGreen300,
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ),
                          Icon(
                            isAr
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            size: 22,
                            color: isDark
                                ? colors.inkPrimary
                                : AppColors.inkPureBlack,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final item in menuItems) ...[
                    _MenuRowTile(item: item),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => _showLogoutSheet(context),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDark ? colors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.authForgotRed.withValues(alpha: 0.7),
                          width: 0.8,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: AppColors.authForgotRed,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            context.strings.logOut,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.5,
                              color: AppColors.authForgotRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem {
  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _MenuRowTile extends StatelessWidget {
  const _MenuRowTile({required this.item});

  final _ProfileMenuItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? colors.border : AppColors.authGreen200,
            width: 0.7,
          ),
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              size: 20,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13,
                  color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                ),
              ),
            ),
            Icon(
              context.isArabic
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              size: 20,
              color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
            ),
          ],
        ),
      ),
    );
  }
}
