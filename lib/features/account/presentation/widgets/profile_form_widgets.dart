import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Bottom sheet allowing the user to take a photo, pick from gallery, or
/// remove a custom profile photo.
class ProfilePhotoSourceSheet extends StatelessWidget {
  const ProfilePhotoSourceSheet({
    required this.hasCustomPhoto,
    required this.onTakePhoto,
    required this.onChooseGallery,
    required this.onRemovePhoto,
    super.key,
  });

  final bool hasCustomPhoto;
  final VoidCallback onTakePhoto;
  final VoidCallback onChooseGallery;
  final VoidCallback onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isArabic = context.isArabic;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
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
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.authGreen100,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'تغيير الصورة الشخصية' : 'Change Profile Photo',
            style: AppTypography.sectionTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
          ),
          const SizedBox(height: 16),
          _PhotoSourceTile(
            icon: Icons.photo_camera_outlined,
            label: isArabic ? 'التقاط صورة' : 'Take Photo',
            onTap: onTakePhoto,
          ),
          const SizedBox(height: 10),
          _PhotoSourceTile(
            icon: Icons.photo_library_outlined,
            label: isArabic ? 'الاختيار من المعرض' : 'Choose from Gallery',
            onTap: onChooseGallery,
          ),
          if (hasCustomPhoto) ...[
            const SizedBox(height: 10),
            _PhotoSourceTile(
              icon: Icons.delete_outline_rounded,
              label: isArabic ? 'إزالة الصورة الحالية' : 'Remove Current Photo',
              isDanger: true,
              onTap: onRemovePhoto,
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoSourceTile extends StatelessWidget {
  const _PhotoSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final foreground = isDanger
        ? AppColors.authForgotRed
        : (isDark ? colors.inkPrimary : AppColors.authGreen500);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? colors.surfaceTint : AppColors.figmaCardBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: foreground),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.5,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Labeled single-line form input used on [ProfileScreen].
class ProfileFieldWidget extends StatelessWidget {
  const ProfileFieldWidget({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.hintText,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : AppColors.figmaCardBg,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            onChanged: onChanged,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12.5,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: AppTypography.bodyMedium.copyWith(
                fontSize: 12.5,
                color: isDark ? colors.inkMuted : AppColors.authGreen300,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
