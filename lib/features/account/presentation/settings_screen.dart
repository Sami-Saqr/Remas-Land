import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';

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
    String selected = currentCode;
    final colors = context.colors;
    final isDark = context.isDarkMode;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                24,
                22,
                24,
                MediaQuery.paddingOf(sheetContext).bottom + 24,
              ),
              decoration: BoxDecoration(
                color: isDark ? colors.surface : AppColors.onPrimary,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.isArabic ? 'اختر اللغة' : 'Choose Language',
                    style: AppTypography.sectionTitle.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _LanguageOptionTile(
                    label: 'English',
                    selected: selected == 'en',
                    onTap: () => setSheetState(() => selected = 'en'),
                  ),
                  const SizedBox(height: 10),
                  _LanguageOptionTile(
                    label: 'العربية',
                    selected: selected == 'ar',
                    onTap: () => setSheetState(() => selected = 'ar'),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        this
                            .context
                            .read<AppSettingsCubit>()
                            .setLanguageCode(selected);
                        Navigator.of(sheetContext).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.authGreen500,
                        foregroundColor: AppColors.figmaBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        context.strings.save,
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 14,
                          color: AppColors.figmaBg,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteAccountSheet(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    showModalBottomSheet<void>(
      context: context,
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
                Icons.delete_outline_rounded,
                size: 32,
                color: AppColors.authForgotRed,
              ),
              const SizedBox(height: 12),
              Text(
                context.isArabic ? 'حذف الحساب' : 'Delete Account',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 16,
                  color: AppColors.authForgotRed,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.isArabic
                    ? 'هل أنت متأكد أنك تريد حذف حسابك؟'
                    : 'Are You Sure You Need To Delete Your Account',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.authForgotRed.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          context.go(AppConstants.routeLogin);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB71C1C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.isArabic ? 'حذف الحساب' : 'Delete Account',
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen100,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.strings.cancel,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13,
                            color: Colors.white,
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
                              context.isArabic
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
                    const SizedBox(height: 18),
                    _SettingGroupLabel(
                      context.isArabic ? 'الإشعارات' : 'Notification',
                    ),
                    const SizedBox(height: 10),
                    _SettingCard(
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
                    _SettingGroupLabel(context.strings.languageTitle),
                    const SizedBox(height: 10),
                    _SettingCard(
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
                    _SettingGroupLabel(
                      context.isArabic ? 'حذف الحساب' : 'Delete Account',
                    ),
                    const SizedBox(height: 10),
                    _SettingCard(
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

class _SettingGroupLabel extends StatelessWidget {
  const _SettingGroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Text(
      text,
      style: AppTypography.bodyMedium.copyWith(
        fontSize: 14,
        color: isDark ? context.colors.inkPrimary : AppColors.inkPureBlack,
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  const _SettingCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.trailing,
    this.labelColor,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : AppColors.onPrimary.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? colors.surfaceTint : AppColors.figmaCardBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13,
                  color: labelColor ??
                      (isDark ? colors.inkPrimary : AppColors.inkPureBlack),
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? colors.surfaceTint : AppColors.figmaCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.authGreen200.withValues(alpha: 0.6),
            width: 0.7,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? const Color(0xFF15803D)
                      : AppColors.authGreen300,
                  width: 1.8,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF15803D),
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.5,
                color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
