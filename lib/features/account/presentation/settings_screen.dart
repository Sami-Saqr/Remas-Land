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
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';

/// Settings screen: theme (light/dark), language (EN/AR), avatar, username,
/// phone number (with OTP verification), delivery address, and logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<String> _avatarOptions = [
    AppAssets.userAvatar,
    AppAssets.accountAvatar,
    AppAssets.cowMascot,
    AppAssets.prodBuffaloMilk,
  ];

  Future<void> _pickAvatar(BuildContext context) async {
    final cubit = context.read<AppSettingsCubit>();
    final current = cubit.state.avatarAsset;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.chooseProfilePictureTitle,
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _avatarOptions.map((asset) {
                final selected = asset == current;
                return GestureDetector(
                  onTap: () async {
                    await cubit.setAvatarAsset(asset);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : AppColors.transparent,
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: AppSpacing.avatarRadiusXl,
                      backgroundImage: AssetImage(asset),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Future<void> _editUsername(
    BuildContext context,
    String currentName,
    String currentPhone,
  ) async {
    final nameController = TextEditingController(text: currentName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.changeUsernameTitle),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: AppStrings.fullNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );

    if (saved == true &&
        nameController.text.trim().isNotEmpty &&
        context.mounted) {
      context.read<AccountBloc>().add(
            AccountProfileUpdated(
              fullName: nameController.text.trim(),
              phone: currentPhone,
            ),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.usernameUpdatedNotice)),
      );
    }
  }

  Future<void> _editPhoneWithVerify(
    BuildContext context,
    String currentName,
    String currentPhone,
  ) async {
    final phoneController = TextEditingController(text: currentPhone);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.changePhoneNumberTitle),
        content: TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: AppStrings.newPhoneNumberLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(AppStrings.sendOtpButton),
          ),
        ],
      ),
    );

    if (proceed != true ||
        phoneController.text.trim().isEmpty ||
        !context.mounted) {
      return;
    }
    final newPhone = phoneController.text.trim();
    final verified = await context.push<bool>(
      AppConstants.routeVerifyOtp,
      extra: OtpVerificationArgs(
        target: newPhone,
        channel: OtpChannel.phone,
        popWithResult: true,
      ),
    );
    if (verified == true && context.mounted) {
      context.read<AccountBloc>().add(
            AccountProfileUpdated(
              fullName: currentName,
              phone: newPhone,
            ),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Phone number verified and updated to $newPhone')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsCubit>().state;
    final accountState = context.watch<AccountBloc>().state;
    final profile = accountState.profile;
    final address = accountState.defaultAddress;

    final currentName = profile?.fullName ?? AppStrings.guestDisplayName;
    final currentPhone = profile?.phone ?? AppStrings.defaultSamplePhone;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text(AppStrings.settingsTitle),
      ),
      body: ListView(
        padding: AppSpacing.cardPaddingLg,
        children: [
          // Profile picture & account edits
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    radius: AppSpacing.avatarRadiusSm,
                    backgroundImage: AssetImage(settings.avatarAsset),
                  ),
                  title: const Text(AppStrings.profilePictureTitle),
                  subtitle: const Text(AppStrings.tapToChangeAvatarSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickAvatar(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text(AppStrings.usernameTitle),
                  subtitle: Text(currentName),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () =>
                      _editUsername(context, currentName, currentPhone),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text(AppStrings.phoneNumberLabel),
                  subtitle: Text(currentPhone),
                  trailing: const Icon(Icons.verified_user_outlined),
                  onTap: () => _editPhoneWithVerify(
                    context,
                    currentName,
                    currentPhone,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text(AppStrings.deliveryAddressTitle),
                  subtitle: Text(
                    address?.shortDisplay ?? AppStrings.addDestination,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppConstants.routeAddresses),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),

          // Appearance & Language
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text(AppStrings.darkThemeTitle),
                  subtitle: Text(
                    settings.themeMode == ThemeMode.dark
                        ? AppStrings.darkModeActive
                        : AppStrings.lightModeActive,
                  ),
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (isDark) => context
                      .read<AppSettingsCubit>()
                      .setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text(AppStrings.languageTitle),
                  subtitle: Text(
                    settings.locale.languageCode == AppStrings.languageCodeAr
                        ? AppStrings.languageArabicLabel
                        : AppStrings.languageEnglishLabel,
                  ),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: AppStrings.languageCodeEn,
                        label: Text(AppStrings.languageLabelEn),
                      ),
                      ButtonSegment(
                        value: AppStrings.languageCodeAr,
                        label: Text(AppStrings.languageLabelAr),
                      ),
                    ],
                    selected: {settings.locale.languageCode},
                    onSelectionChanged: (selected) {
                      context
                          .read<AppSettingsCubit>()
                          .setLanguageCode(selected.first);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),

          // Logout button
          SizedBox(
            height: AppSpacing.buttonHeightPrimary,
            child: ElevatedButton.icon(
              onPressed: () async {
                await context.read<AuthCubit>().logout();
                if (context.mounted) {
                  context.go(AppConstants.routeLogin);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onPrimary,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.radiusButton,
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                AppStrings.logOutUppercase,
                style: AppTypography.primaryButton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
