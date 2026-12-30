import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Section header label used in [SettingsScreen].
class SettingGroupLabelWidget extends StatelessWidget {
  const SettingGroupLabelWidget(this.text, {super.key});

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

/// Interactive setting row card with leading circular icon and trailing widget.
class SettingCardWidget extends StatelessWidget {
  const SettingCardWidget({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.trailing,
    this.labelColor,
    this.onTap,
    super.key,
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
          color: isDark
              ? colors.surface
              : AppColors.onPrimary.withValues(alpha: 0.7),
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
                  color:
                      labelColor ??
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

/// Bottom sheet for choosing between English and Arabic locales.
class SettingsLanguageSheet extends StatefulWidget {
  const SettingsLanguageSheet({
    required this.initialCode,
    required this.onSave,
    super.key,
  });

  final String initialCode;
  final ValueChanged<String> onSave;

  @override
  State<SettingsLanguageSheet> createState() => _SettingsLanguageSheetState();
}

class _SettingsLanguageSheetState extends State<SettingsLanguageSheet> {
  late String _selected = widget.initialCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        22,
        24,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : AppColors.onPrimary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
            selected: _selected == 'en',
            onTap: () => setState(() => _selected = 'en'),
          ),
          const SizedBox(height: 10),
          _LanguageOptionTile(
            label: 'العربية',
            selected: _selected == 'ar',
            onTap: () => setState(() => _selected = 'ar'),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => widget.onSave(_selected),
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
                      ? AppColors.radioSuccessGreen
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
                        color: AppColors.radioSuccessGreen,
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

/// Confirmation bottom sheet for account deletion.
class SettingsDeleteAccountSheet extends StatelessWidget {
  const SettingsDeleteAccountSheet({
    required this.onConfirmDelete,
    required this.onCancel,
    super.key,
  });

  final VoidCallback onConfirmDelete;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.paddingOf(context).bottom + 24,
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
                    onPressed: onConfirmDelete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.dangerCrimson,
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
                    onPressed: onCancel,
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
  }
}
