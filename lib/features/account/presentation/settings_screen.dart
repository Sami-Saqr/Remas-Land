import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_provider.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';
import 'package:remas_land/features/auth/presentation/otp_verification_screen.dart';

/// Settings screen: theme (light/dark), language (EN/AR), avatar, username,
/// phone number (with OTP verification), delivery address, and logout.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<String> _avatarOptions = [
    AppAssets.userAvatar,
    AppAssets.accountAvatar,
    AppAssets.cowMascot,
    AppAssets.prodBuffaloMilk,
  ];

  Future<void> _pickAvatar(BuildContext context, WidgetRef ref) async {
    final current = ref.read(avatarAssetProvider);
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose Profile Picture', style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _avatarOptions.map((asset) {
                final selected = asset == current;
                return GestureDetector(
                  onTap: () async {
                    await ref
                        .read(avatarAssetProvider.notifier)
                        .setAvatarAsset(asset);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? AppColors.primary : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 30,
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
    WidgetRef ref,
    String currentName,
    String currentPhone,
  ) async {
    final ctrl = TextEditingController(text: currentName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Username'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Full Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && ctrl.text.trim().isNotEmpty) {
      await ref.read(accountRepositoryProvider).updateProfile(
            fullName: ctrl.text.trim(),
            phone: currentPhone,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username updated')),
        );
      }
    }
  }

  Future<void> _editPhoneWithVerify(
    BuildContext context,
    WidgetRef ref,
    String currentName,
    String currentPhone,
  ) async {
    final ctrl = TextEditingController(text: currentPhone);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Phone Number'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'New Phone Number'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Send OTP'),
          ),
        ],
      ),
    );

    if (proceed != true || ctrl.text.trim().isEmpty || !context.mounted) return;
    final newPhone = ctrl.text.trim();
    final verified = await context.push<bool>(
      AppConstants.routeVerifyOtp,
      extra: OtpVerificationArgs(
        target: newPhone,
        channel: OtpChannel.phone,
        popWithResult: true,
      ),
    );
    if (verified == true) {
      await ref.read(accountRepositoryProvider).updateProfile(
            fullName: currentName,
            phone: newPhone,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Phone number verified and updated to $newPhone')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final avatarAsset = ref.watch(avatarAssetProvider);
    final profile = ref.watch(userProfileProvider).value;
    final address = ref.watch(defaultAddressProvider).value;

    final currentName = profile?.fullName ?? 'Remas Guest';
    final currentPhone = profile?.phone ?? '+20 100 000 0000';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Settings & Preferences'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Profile picture & account edits
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage(avatarAsset),
                  ),
                  title: const Text('Profile Picture'),
                  subtitle: const Text('Tap to change avatar'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickAvatar(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Username'),
                  subtitle: Text(currentName),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () =>
                      _editUsername(context, ref, currentName, currentPhone),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone Number'),
                  subtitle: Text(currentPhone),
                  trailing: const Icon(Icons.verified_user_outlined),
                  onTap: () => _editPhoneWithVerify(
                    context,
                    ref,
                    currentName,
                    currentPhone,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Delivery Address'),
                  subtitle: Text(address?.shortDisplay ?? 'Add destination'),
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
                  title: const Text('Dark Theme'),
                  subtitle: Text(
                    themeMode == ThemeMode.dark ? 'Dark mode active' : 'Light mode active',
                  ),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (isDark) => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Language'),
                  subtitle: Text(
                    locale.languageCode == 'ar' ? 'العربية (AR)' : 'English (EN)',
                  ),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'ar', label: Text('AR')),
                    ],
                    selected: {locale.languageCode},
                    onSelectionChanged: (selected) {
                      ref
                          .read(localeProvider.notifier)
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
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => context.go(AppConstants.routeLogin),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'LOG OUT',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
