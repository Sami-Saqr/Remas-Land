import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_provider.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';

/// More & Account screen — Figma node 4-1860.
///
/// Displays: profile card, quick-access bento cards, morning pass banner,
/// Explore section, Account & Care section, and logout action.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final avatarAsset = ref.watch(avatarAssetProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(AppStrings.navMore),
        automaticallyImplyLeading: false,
      ),
      body: profileAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(userProfileProvider),
        ),
        data: (profile) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            116,
          ),
          children: [
            // ── Top Customer Profile Card ──────────────────────────────────
            _ProfileCard(
              profile: profile,
              avatarAsset: avatarAsset,
              onEditTap: () => context.push(AppConstants.routeProfile),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Quick Access Bento Cards ───────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _BentoCard(
                    iconData: Icons.receipt_long_outlined,
                    iconBgColor: const Color(0x1A1D4ED8),
                    iconColor: const Color(0xFF1D4ED8),
                    badgeLabel: '2 active',
                    title: 'Orders',
                    subtitle: 'Track & reorder fast',
                    accentGlowColor: const Color(0x0D0037B0),
                    onTap: () => context.push(AppConstants.routeOrders),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _BentoCard(
                    iconData: Icons.card_giftcard_outlined,
                    iconBgColor: AppColors.badgeTint,
                    iconColor: AppColors.primary,
                    badgeLabel: '2 active',
                    title: 'Rewards',
                    subtitle: 'Free desserts ready',
                    accentGlowColor: const Color(0x1AFE932C),
                    onTap: () => context.push(AppConstants.routeRewards),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Morning Milking Pass Banner ────────────────────────────────
            if (profile.hasMorningPass) ...[
              _MorningPassBanner(),
              const SizedBox(height: AppSpacing.md),
            ],

            // ── EXPLORE section ───────────────────────────────────────────
            const _SectionHeader(label: AppStrings.exploreSectionHeader),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuRow(
                    iconData: Icons.favorite_border,
                    iconBgColor: AppColors.surfaceSoft,
                    iconColor: const Color(0xFF1D4ED8),
                    title: 'Favorites & Saved Lists',
                    subtitle: '6 artisanal items saved',
                    onTap: () => context.push(AppConstants.routeFavorites),
                  ),
                  const Divider(height: 1, indent: 60),
                  _MenuRow(
                    iconData: Icons.person_add_outlined,
                    iconBgColor: AppColors.badgeTint,
                    iconColor: AppColors.primary,
                    title: 'Invite a Friend',
                    subtitle: 'Share the artisanal love',
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 60),
                  _MenuRow(
                    iconData: Icons.local_offer_outlined,
                    iconBgColor: AppColors.surfaceSoft,
                    iconColor: const Color(0xFF1D4ED8),
                    title: 'Promo Codes & Vouchers',
                    subtitle: 'Discounts on cream & desserts',
                    onTap: () => context.push(AppConstants.routePromos),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── ACCOUNT & CARE section ─────────────────────────────────────
            const _SectionHeader(label: AppStrings.accountCareSectionHeader),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuRow(
                    iconData: Icons.location_on_outlined,
                    iconBgColor: AppColors.badgeTint,
                    iconColor: AppColors.primary,
                    title: 'Delivery Addresses',
                    subtitle: 'Zamalek, Maadi (2 saved)',
                    onTap: () => context.push(AppConstants.routeAddresses),
                  ),
                  const Divider(height: 1, indent: 60),
                  _MenuRow(
                    iconData: Icons.chat_bubble_outline,
                    iconBgColor: AppColors.surfaceSoft,
                    iconColor: const Color(0xFF1D4ED8),
                    title: 'Chat with Us',
                    subtitle: 'Speak with our master dairy concierge',
                    onTap: () => context.push(AppConstants.routeChatbot),
                  ),
                  const Divider(height: 1, indent: 60),
                  _MenuRow(
                    iconData: Icons.settings_outlined,
                    iconBgColor: AppColors.badgeTint,
                    iconColor: AppColors.primary,
                    title: 'Settings & Preferences',
                    subtitle: 'Dietary tags, cold packaging alerts',
                    onTap: () => context.push(AppConstants.routeSettings),
                  ),
                  const Divider(height: 1, indent: 60),
                  _MenuRow(
                    iconData: Icons.help_outline,
                    iconBgColor: AppColors.badgeTint,
                    iconColor: AppColors.primary,
                    title: 'Help & FAQs',
                    subtitle: 'Delivery zones, shelf life & storage',
                    onTap: () => context.push(AppConstants.routeHelp),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Logout ─────────────────────────────────────────────────────
            InkWell(
              onTap: () async {
                await ref.read(prefsServiceProvider).setLoggedIn(false);
                if (context.mounted) {
                  context.go(AppConstants.routeLogin);
                }
              },
              borderRadius: AppRadii.radiusMd,
              child: Container(
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0x66FFDAD6),
                  borderRadius: AppRadii.radiusMd,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.logout,
                      size: 18,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      AppStrings.logOut,
                      style: AppTypography.bodySemiBold.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Text(
                AppStrings.brandVersionFooter,
                style: AppTypography.caption.copyWith(
                  color: AppColors.inkFaint,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.avatarAsset,
    required this.onEditTap,
  });

  final UserProfileEntity profile;
  final String avatarAsset;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          // Avatar with edit badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: AssetImage(avatarAsset),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.shadowCard,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.edit,
                    size: 10,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          // Name & info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName,
                  style: AppTypography.bodySemiBold.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  profile.phone,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Baladi Milk Club • ${profile.tierLabel}',
                  style: AppTypography.overline.copyWith(
                    color: const Color(0xFF2563EB),
                    fontSize: 10,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          // Edit button
          GestureDetector(
            onTap: onEditTap,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.badgeTint,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({
    required this.iconData,
    required this.iconBgColor,
    required this.iconColor,
    required this.badgeLabel,
    required this.title,
    required this.subtitle,
    required this.accentGlowColor,
    required this.onTap,
  });

  final IconData iconData;
  final Color iconBgColor;
  final Color iconColor;
  final String badgeLabel;
  final String title;
  final String subtitle;
  final Color accentGlowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 144,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.radiusMd,
          boxShadow: AppShadows.shadowCard,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Glow accent
            Positioned(
              bottom: -16,
              right: -16,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: accentGlowColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Icon circle
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(iconData, size: 20, color: iconColor),
                    ),
                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1D4ED8),
                        borderRadius: AppRadii.radiusPill,
                      ),
                      child: Text(
                        badgeLabel,
                        style: AppTypography.overline.copyWith(
                          color: AppColors.onPrimary,
                          fontSize: 10,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  title,
                  style: AppTypography.bodySemiBold.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MorningPassBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF1E40AF)],
          stops: [0, 0.5, 1],
        ),
        borderRadius: AppRadii.radiusMd,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A3B82F6),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.overlayWhite15,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.local_shipping_outlined,
              size: 18,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Morning Milking Pass',
                  style: AppTypography.bodySemiBold.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Guaranteed delivery before 7:00 AM',
                  style: AppTypography.caption.copyWith(
                    color: const Color(0xFFDBEAFE),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.radiusPill,
              boxShadow: AppShadows.shadowCard,
            ),
            child: Text(
              'Active',
              style: AppTypography.overline.copyWith(
                color: const Color(0xFF2563EB),
                fontWeight: FontWeight.w700,
                fontSize: 10,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Text(
        label,
        style: AppTypography.overline.copyWith(
          color: AppColors.inkSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.65,
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.iconData,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData iconData;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: AppRadii.radiusSm,
              ),
              alignment: Alignment.center,
              child: Icon(iconData, size: 18, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySemiBold.copyWith(fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkSecondary,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
