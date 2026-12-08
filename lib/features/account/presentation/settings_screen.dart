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
    final strings = context.strings;
    final colors = context.colors;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.chooseProfilePictureTitle,
              style: AppTypography.sectionTitle.copyWith(
                color: colors.inkPrimary,
              ),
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
                            ? colors.accentPrimary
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
    final strings = context.strings;
    final nameController = TextEditingController(text: currentName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.changeUsernameTitle),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: strings.fullNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.save),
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
        SnackBar(content: Text(strings.usernameUpdatedNotice)),
      );
    }
  }

  Future<void> _editPhoneWithVerify(
    BuildContext context,
    String currentName,
    String currentPhone,
  ) async {
    final strings = context.strings;
    final phoneController = TextEditingController(text: currentPhone);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.changePhoneNumberTitle),
        content: TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: strings.newPhoneNumberLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.sendOtpButton),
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
        SnackBar(content: Text(strings.phoneUpdatedNotice(newPhone))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsCubit>().state;
    final accountState = context.watch<AccountBloc>().state;
    final profile = accountState.profile;
    final address = accountState.defaultAddress;
    final strings = context.strings;
    final colors = context.colors;

    final currentName = profile?.fullName ?? strings.guestDisplayName;
    final currentPhone = profile?.phone ?? AppStrings.defaultSamplePhone;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.settingsTitle),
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
                  title: Text(strings.profilePictureTitle),
                  subtitle: Text(strings.tapToChangeAvatarSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickAvatar(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(strings.usernameTitle),
                  subtitle: Text(currentName),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () =>
                      _editUsername(context, currentName, currentPhone),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(strings.phoneNumberLabel),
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
                  title: Text(strings.deliveryAddressTitle),
                  subtitle: Text(
                    address?.shortDisplay ?? strings.addDestination,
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
                  title: Text(strings.darkThemeTitle),
                  subtitle: Text(
                    settings.themeMode == ThemeMode.dark
                        ? strings.darkModeActive
                        : strings.lightModeActive,
                  ),
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (isDark) => context
                      .read<AppSettingsCubit>()
                      .setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: Text(strings.languageTitle),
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
                backgroundColor: colors.error,
                foregroundColor: AppColors.onPrimary,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.radiusButton,
                ),
              ),
              icon: const Icon(Icons.logout),
              label: Text(
                strings.logOutUppercase,
                style: AppTypography.primaryButton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
