/// Edit Profile screen for updating avatar, name, phone, email, gender, and
/// date of birth.
///
/// State: [AccountBloc] (profile fields), [AppSettingsCubit] (avatar path).
/// Edit photo picker sheet and form inputs in `profile_form_widgets.dart`.
library;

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
import 'package:remas_land/features/account/domain/user_gender.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/account/presentation/widgets/profile_form_widgets.dart';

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
  UserGender _gender = UserGender.male;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AccountBloc>().state;
    final profile = state.profile;
    _nameController = TextEditingController(text: profile?.fullName ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _emailController = TextEditingController(
      text: state.email.isNotEmpty ? state.email : 'example@example.com',
    );
    _dobController = TextEditingController(text: state.dateOfBirth);
    _gender = UserGender.fromStorage(state.gender);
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
    final incomingGender = UserGender.fromStorage(state.gender);
    if (_gender != incomingGender) {
      setState(() => _gender = incomingGender);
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
    final currentAvatar = context.read<AppSettingsCubit>().state.avatarAsset;
    final hasCustomPhoto = !currentAvatar.startsWith('assets/');

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => ProfilePhotoSourceSheet(
        hasCustomPhoto: hasCustomPhoto,
        onTakePhoto: () {
          Navigator.of(sheetContext).pop();
          _pickPhoto(ImageSource.camera);
        },
        onChooseGallery: () {
          Navigator.of(sheetContext).pop();
          _pickPhoto(ImageSource.gallery);
        },
        onRemovePhoto: () {
          Navigator.of(sheetContext).pop();
          context.read<AppSettingsCubit>().setAvatarAsset(AppAssets.userAvatar);
        },
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 5, 10),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;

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
    final months = context.isArabic ? monthsAr : monthsEn;
    setState(() {
      _dobController.text =
          '${picked.day} ${months[picked.month - 1]} ${picked.year}';
    });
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
        gender: _gender.storageValue,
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
                            color: isDark
                                ? colors.surface
                                : AppColors.onPrimary,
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
                      ProfileFieldWidget(
                        label: isAr ? 'الاسم بالكامل' : 'Full Name',
                        controller: _nameController,
                        onChanged: (_) => _dirty = true,
                      ),
                      const SizedBox(height: 14),
                      ProfileFieldWidget(
                        label: context.strings.phoneNumberLabel,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        onChanged: (_) => _dirty = true,
                      ),
                      const SizedBox(height: 14),
                      ProfileFieldWidget(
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
                        children: UserGender.values.map((genderOption) {
                          final selected = _gender == genderOption;
                          final genderLabel = genderOption.localizedLabel(
                            isArabic: isAr,
                          );
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _dirty = true;
                                _gender = genderOption;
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
                                  genderLabel,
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
                      ProfileFieldWidget(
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
