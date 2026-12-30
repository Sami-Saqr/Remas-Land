/// App settings screen for notifications toggle, language switching (AR/EN),
/// and account deletion confirmation.
///
/// State: [AppSettingsCubit] (locale & avatar).
/// Edit language/delete bottom sheets and row cards in `settings_widgets.dart`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/widgets/settings_widgets.dart';

/// Settings screen matching Figma nodes 221:6176 (Setting), 221:6245
/// (Choose Language bottom sheet), and 221:6423 (Delete Account bottom sheet).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  void _showLanguageSheet(BuildContext context, String currentCode) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SettingsLanguageSheet(
        initialCode: currentCode,
        onSave: (selected) {
          this.context.read<AppSettingsCubit>().setLanguageCode(selected);
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  void _showDeleteAccountSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SettingsDeleteAccountSheet(
        onConfirmDelete: () {
          Navigator.of(sheetContext).pop();
          context.go(AppConstants.routeLogin);
        },
        onCancel: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final settings = context.watch<AppSettingsCubit>().state;
    final langCode = settings.locale.languageCode;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBrandHeader(showBackButton: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                                settings.avatarAsset,
                                fallbackAsset: AppAssets.remasCreamy,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                context.strings.brandName,
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.inkPureBlack,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SettingGroupLabelWidget(
                      context.isArabic ? 'الإشعارات' : 'Notification',
                    ),
                    const SizedBox(height: 10),
                    SettingCardWidget(
                      icon: Icons.notifications_active_outlined,
                      iconColor: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
                      label: context.isArabic ? 'الإشعارات' : 'Notification',
                      trailing: Switch.adaptive(
                        value: _notificationsEnabled,
                        activeTrackColor: AppColors.authGreen500,
                        activeThumbColor: Colors.white,
                        onChanged: (v) =>
                            setState(() => _notificationsEnabled = v),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SettingGroupLabelWidget(context.strings.languageTitle),
                    const SizedBox(height: 10),
                    SettingCardWidget(
                      icon: Icons.language_rounded,
                      iconColor: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
                      label: context.isArabic ? 'لغة التطبيق' : 'App Language',
                      onTap: () => _showLanguageSheet(context, langCode),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.authGreen500,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: AppColors.figmaBg,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              langCode == 'ar' ? 'العربية' : 'EN',
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.figmaBg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SettingGroupLabelWidget(
                      context.isArabic ? 'حذف الحساب' : 'Delete Account',
                    ),
                    const SizedBox(height: 10),
                    SettingCardWidget(
                      icon: Icons.delete_outline_rounded,
                      iconColor: AppColors.authForgotRed,
                      label: context.isArabic ? 'حذف الحساب' : 'Delete Account',
                      labelColor: AppColors.authForgotRed,
                      onTap: () => _showDeleteAccountSheet(context),
                      trailing: const Icon(
                        Icons.warning_amber_rounded,
                        size: 22,
                        color: AppColors.authForgotRed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
