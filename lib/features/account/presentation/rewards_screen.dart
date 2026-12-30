import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';

/// Rewards screen displaying user points and redeemable test rewards.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  final Set<String> _redeemedIds = {};

  static const Map<String, IconData> _rewardIcons = {
    'reward_free_delivery': Icons.local_shipping_outlined,
    'reward_dairy_discount': Icons.discount_outlined,
    'reward_free_qashtouta': Icons.cake_outlined,
    'reward_cheese_discount': Icons.card_giftcard_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final profile = context.select((AccountBloc bloc) => bloc.state.profile);
    final points = profile?.rewardsCount ?? 420;
    final tier = profile?.tierLabel ?? strings.goldMemberTier;
    final rewards = strings.rewardsList;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.rewardsTitle),
      ),
      body: ListView(
        padding: AppSpacing.cardPaddingLg,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppRadii.radiusXl,
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: AppSpacing.avatarRadiusLg,
                  backgroundColor: AppColors.overlayWhite20,
                  child: Icon(
                    Icons.stars_rounded,
                    color: AppColors.accentGold,
                    size: AppSpacing.xxxl,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tier.toUpperCase(),
                        style: AppTypography.overline.copyWith(
                          color: AppColors.accentGold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        strings.rewardPointsHero(points),
                        style: AppTypography.pageTitle.copyWith(
                          color: AppColors.onPrimary,
                          fontSize: 26,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text(
            strings.availableRewardsTitle,
            style: AppTypography.sectionTitle.copyWith(
              color: colors.inkPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...rewards.map((reward) {
            final redeemed = _redeemedIds.contains(reward.id);
            final icon =
                _rewardIcons[reward.id] ?? Icons.card_giftcard_outlined;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: AppSpacing.avatarRadiusMd,
                      backgroundColor: colors.surfaceTint,
                      child: Icon(icon, color: colors.accentPrimary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reward.title,
                            style: AppTypography.bodySemiBold.copyWith(
                              color: colors.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            reward.description,
                            style: AppTypography.caption.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            strings.rewardPointsTag(reward.points),
                            style: AppTypography.overline.copyWith(
                              color: colors.amberAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ElevatedButton(
                      onPressed: redeemed
                          ? null
                          : () {
                              setState(() => _redeemedIds.add(reward.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    strings.rewardRedeemedNotice(reward.title),
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: AppColors.onPrimary,
                      ),
                      child: Text(
                        redeemed ? strings.claimedLabel : strings.redeemLabel,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
