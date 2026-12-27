import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';

/// Edit Profile screen matching Figma node 281:5651 with camera & gallery
/// profile photo picking persisted via [AppSettingsCubit].
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _imagePicker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _dobController;
  String _gender = 'Male';
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AccountBloc>().state;
    final profile = state.profile;
    _nameController = TextEditingController(
      text: profile?.fullName ?? '',
    );
    _phoneController = TextEditingController(
      text: profile?.phone ?? '',
    );
    _emailController = TextEditingController(
      text: state.email.isNotEmpty ? state.email : 'example@example.com',
    );
    _dobController = TextEditingController(
      text: state.dateOfBirth,
    );
    _gender = state.gender;
  }

  void _syncFromAccountState(AccountState state) {
    if (_dirty) return;
    final profile = state.profile;
    if (profile != null) {
      if (_nameController.text != profile.fullName) {
        _nameController.text = profile.fullName;
      }
      if (_phoneController.text != profile.phone) {
        _phoneController.text = profile.phone;
      }
    }
    if (state.email.isNotEmpty && _emailController.text != state.email) {
      _emailController.text = state.email;
    }
    if (state.dateOfBirth.isNotEmpty &&
        _dobController.text != state.dateOfBirth) {
      _dobController.text = state.dateOfBirth;
    }
    if (_gender != state.gender) {
      setState(() => _gender = state.gender);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final appDir = await getApplicationDocumentsDirectory();
      final ext = p.extension(picked.path).isNotEmpty
          ? p.extension(picked.path)
          : '.jpg';
      final savedPath = p.join(
        appDir.path,
        'profile_avatar_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await File(picked.path).copy(savedPath);

      if (!mounted) return;
      await context.read<AppSettingsCubit>().setAvatarAsset(savedPath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isArabic
                ? 'تم تحديث الصورة الشخصية'
                : 'Profile photo updated',
          ),
          duration: AppConstants.snackbarShortDuration,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isArabic
                ? 'تعذّر الوصول إلى الكاميرا أو المعرض. تحقق من الأذونات.'
                : 'Could not access camera or gallery. Check permissions.',
          ),
        ),
      );
    }
  }

  void _showPhotoSourceSheet() {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final currentAvatar = context.read<AppSettingsCubit>().state.avatarAsset;
    final hasCustomPhoto = !currentAvatar.startsWith('assets/');

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            16,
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
                context.isArabic
                    ? 'تغيير الصورة الشخصية'
                    : 'Change Profile Photo',
                style: AppTypography.sectionTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
              const SizedBox(height: 16),
              _PhotoSourceTile(
                icon: Icons.photo_camera_outlined,
                label: context.isArabic ? 'التقاط صورة' : 'Take Photo',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickPhoto(ImageSource.camera);
                },
              ),
              const SizedBox(height: 10),
              _PhotoSourceTile(
                icon: Icons.photo_library_outlined,
                label: context.isArabic
                    ? 'الاختيار من المعرض'
                    : 'Choose from Gallery',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              if (hasCustomPhoto) ...[
                const SizedBox(height: 10),
                _PhotoSourceTile(
                  icon: Icons.delete_outline_rounded,
                  label: context.isArabic
                      ? 'إزالة الصورة الحالية'
                      : 'Remove Current Photo',
                  isDanger: true,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.read<AppSettingsCubit>().setAvatarAsset(
                      AppAssets.userAvatar,
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 5, 10),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      final isAr = context.isArabic;
      const monthsEn = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      const monthsAr = [
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر',
      ];
      final months = isAr ? monthsAr : monthsEn;
      setState(() {
        _dobController.text =
            '${picked.day} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  void _saveChanges() {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isArabic
                ? 'يرجى إدخال الاسم بالكامل'
                : 'Please enter your full name',
          ),
        ),
      );
      return;
    }
    context.read<AccountBloc>().add(
      AccountProfileUpdated(
        fullName: name,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        gender: _gender,
        dateOfBirth: _dobController.text.trim(),
      ),
    );
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.isArabic
              ? 'تم تحديث الملف الشخصي بنجاح'
              : 'Profile updated successfully',
        ),
        duration: AppConstants.snackbarShortDuration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final avatarPath = context.select(
      (AppSettingsCubit c) => c.state.avatarAsset,
    );

    final isAr = context.isArabic;
    return BlocListener<AccountBloc, AccountState>(
      listener: (context, state) => _syncFromAccountState(state),
      child: Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            children: [
              const AppBrandHeader(showBackButton: true),
              const SizedBox(height: 16),
              // Avatar with camera badge
              GestureDetector(
                onTap: _showPhotoSourceSheet,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundImage: appAvatarImageProvider(
                        avatarPath,
                        fallbackAsset: AppAssets.remasCreamy,
                      ),
                    ),
                    PositionedDirectional(
                      end: -2,
                      bottom: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDark ? colors.surface : AppColors.onPrimary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.authGreen200.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.photo_camera_outlined,
                          size: 16,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.authGreen500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showPhotoSourceSheet,
                child: Text(
                  isAr ? 'تغيير الصورة' : 'Change Photo',
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.authGreen300,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileField(
                      label: isAr ? 'الاسم بالكامل' : 'Full Name',
                      controller: _nameController,
                      onChanged: (_) => _dirty = true,
                    ),
                    const SizedBox(height: 14),
                    _ProfileField(
                      label: context.strings.phoneNumberLabel,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => _dirty = true,
                    ),
                    const SizedBox(height: 14),
                    _ProfileField(
                      label: context.strings.emailAddressLabel,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => _dirty = true,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr ? 'النوع' : 'GENDER',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Male', 'Female'].map((g) {
                        final selected = _gender == g;
                        final gLabel = isAr
                            ? (g == 'Male' ? 'ذكر' : 'أنثى')
                            : g;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _dirty = true;
                              _gender = g;
                            }),
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.authGreen500
                                    : (isDark
                                          ? colors.surface
                                          : AppColors.figmaCardBg),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                gLabel,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: selected
                                      ? AppColors.figmaBg
                                      : (isDark
                                            ? colors.inkPrimary
                                            : AppColors.authGreen500),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    _ProfileField(
                      label: isAr ? 'تاريخ الميلاد' : 'Date of Birth',
                      controller: _dobController,
                      hintText: isAr ? 'تاريخ الميلاد' : 'Date of birth',
                      readOnly: true,
                      onTap: () {
                        _dirty = true;
                        _pickDate();
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isAr ? 'حفظ التغييرات' : 'Save Changes',
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 15,
                            color: AppColors.figmaBg,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: GestureDetector(
                        onTap: () =>
                            context.push(AppConstants.routeChangePassword),
                        child: Text(
                          isAr ? 'تغيير كلمة المرور' : 'Change Password',
                          style: AppTypography.caption.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? colors.inkSecondary
                                : AppColors.authGreen500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
    final fg = isDanger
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
            Icon(icon, size: 22, color: fg),
            const SizedBox(width: 12),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13.5,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.hintText,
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
