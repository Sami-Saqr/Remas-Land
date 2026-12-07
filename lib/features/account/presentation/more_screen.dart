import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';

/// More & Account screen — Figma node 4-1860.
///
/// Displays: profile card, quick-access bento cards, morning pass banner,
/// Explore section, Account & Care section, and logout action.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final avatarAsset = context.select(
      (AppSettingsCubit cubit) => cubit.state.avatarAsset,
    );
    final strings = context.strings;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        title: Text(strings.navSettings),
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, state) {
          if (state.status == AccountStatus.error && state.profile == null) {
            return AppErrorView(
              onRetry: () =>
                  context.read<AccountBloc>().add(const AccountStarted()),
            );
          }
          final profile = state.profile;
          if (profile == null) {
            return const AppLoadingView();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.navBarClearanceLg,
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
                      iconBgColor: colors.badgeTint,
                      iconColor: colors.accentPrimary,
                      badgeLabel: strings.activeCountBadge(2),
                      title: strings.ordersBentoTitle,
                      subtitle: strings.ordersBentoSubtitle,
                      accentGlowColor: AppColors.bentoOrdersGlow,
                      onTap: () => context.push(AppConstants.routeOrders),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _BentoCard(
                      iconData: Icons.card_giftcard_outlined,
                      iconBgColor: colors.surfaceTint,
                      iconColor: colors.accentPrimary,
                      badgeLabel: strings.activeCountBadge(2),
                      title: strings.rewardsBentoTitle,
                      subtitle: strings.rewardsBentoSubtitle,
                      accentGlowColor: AppColors.bentoRewardsGlow,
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

              // ── Unified Menu List ─────────────────────────────────────────
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuRow(
                      iconData: Icons.favorite_border,
                      iconBgColor: colors.surfaceTint,
                      iconColor: colors.accentPrimary,
                      title: strings.favoritesTitle,
                      onTap: () => context.push(AppConstants.routeFavorites),
                    ),
                    const Divider(height: 1, indent: 60),
                    _MenuRow(
                      iconData: Icons.person_add_outlined,
                      iconBgColor: colors.badgeTint,
                      iconColor: colors.accentPrimary,
                      title: strings.inviteAFriendTitle,
                      onTap: () {},
                    ),
                    const Divider(height: 1, indent: 60),
                    _MenuRow(
                      iconData: Icons.local_offer_outlined,
                      iconBgColor: colors.surfaceTint,
                      iconColor: colors.accentPrimary,
                      title: strings.promosTitle,
                      onTap: () => context.push(AppConstants.routePromos),
                    ),
                    const Divider(height: 1, indent: 60),
                    _MenuRow(
                      iconData: Icons.location_on_outlined,
                      iconBgColor: colors.badgeTint,
                      iconColor: colors.accentPrimary,
                      title: strings.deliveryAddressesTitle,
                      onTap: () => context.push(AppConstants.routeAddresses),
                    ),
                    const Divider(height: 1, indent: 60),
                    _MenuRow(
                      iconData: Icons.chat_bubble_outline,
                      iconBgColor: colors.surfaceTint,
                      iconColor: colors.accentPrimary,
                      title: strings.chatWithUsTitle,
                      onTap: () => context.push(AppConstants.routeChatbot),
                    ),
                    const Divider(height: 1, indent: 60),
                    _MenuRow(
                      iconData: Icons.settings_outlined,
                      iconBgColor: colors.badgeTint,
                      iconColor: colors.accentPrimary,
                      title: strings.settingsTitle,
                      onTap: () => context.push(AppConstants.routeSettings),
                    ),
                    const Divider(height: 1, indent: 60),
                    _MenuRow(
                      iconData: Icons.help_outline,
                      iconBgColor: colors.badgeTint,
                      iconColor: colors.accentPrimary,
                      title: strings.helpAndFaqsTitle,
                      onTap: () => context.push(AppConstants.routeHelp),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Logout ─────────────────────────────────────────────────────
              InkWell(
                onTap: () async {
                  await context.read<AuthCubit>().logout();
                  if (context.mounted) {
                    context.go(AppConstants.routeLogin);
                  }
                },
                borderRadius: AppRadii.radiusMd,
                child: Container(
                  height: AppSpacing.buttonHeightMd,
                  decoration: BoxDecoration(
                    color: colors.errorTint,
                    borderRadius: AppRadii.radiusMd,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.logout,
                        size: AppSpacing.iconSizeMd,
                        color: colors.error,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        strings.logOut,
                        style: AppTypography.bodySemiBold.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Text(
                  strings.brandVersionFooter,
                  style: AppTypography.caption.copyWith(
                    color: colors.inkFaint,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          );
        },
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
    final colors = context.colors;
    final strings = context.strings;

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
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: colors.brandPrimary,
                    shape: BoxShape.circle,
                    boxShadow: colors.cardShadow,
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
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 16,
                    color: colors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  profile.phone,
                  style: AppTypography.caption.copyWith(
                    color: colors.inkSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.clubTierLabel(profile.tierLabel),
                  style: AppTypography.overline.copyWith(
                    color: colors.accentPrimary,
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
              decoration: BoxDecoration(
                color: colors.badgeTint,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.chevron_right,
                size: 18,
                color: colors.accentPrimary,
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
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 144,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.radiusMd,
          border: context.isDarkMode ? Border.all(color: colors.border) : null,
          boxShadow: colors.cardShadow,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Glow accent
            PositionedDirectional(
              bottom: -16,
              end: -16,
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
                      decoration: BoxDecoration(
                        color: colors.brandPrimary,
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
                  style: AppTypography.bodySemiBold.copyWith(
                    fontSize: 16,
                    color: colors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: colors.inkSecondary,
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
    final strings = context.strings;
    final colors = context.colors;

    return Container(
      padding: AppSpacing.cardPaddingMd,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.morningPassGradientMid,
            AppColors.primary,
          ],
          stops: [0, 0.5, 1],
        ),
        borderRadius: AppRadii.radiusMd,
        boxShadow: AppShadows.shadowBlueGlow,
      ),
      child: Row(
        children: [
          Container(
            width: AppSpacing.iconCircleMd,
            height: AppSpacing.iconCircleMd,
            decoration: const BoxDecoration(
              color: AppColors.overlayWhite15,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.local_shipping_outlined,
              size: AppSpacing.iconSizeMd,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.morningMilkingPassTitle,
                  style: AppTypography.bodySemiBold.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: AppSpacing.lg,
                  ),
                ),
                Text(
                  strings.morningMilkingPassSubtitle,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onPrimaryMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.compact,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadii.radiusPill,
              boxShadow: colors.cardShadow,
            ),
            child: Text(
              strings.activeBadgeLabel,
              style: AppTypography.overline.copyWith(
                color: colors.accentPrimary,
                fontWeight: FontWeight.w700,
                fontSize: AppSpacing.compact,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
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
    required this.onTap,
  });

  final IconData iconData;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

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
              child: Text(
                title,
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 16,
                  color: colors.inkPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: colors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
