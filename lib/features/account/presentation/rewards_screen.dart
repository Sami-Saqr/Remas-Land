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

  static const List<
      ({String id, String title, String description, int points, IconData icon})>
      _rewards = [
    (
      id: 'reward_free_delivery',
      title: 'Free Morning Delivery',
      description: 'Valid on your next farm-fresh order before 10 AM.',
      points: 150,
      icon: Icons.local_shipping_outlined,
    ),
    (
      id: 'reward_dairy_discount',
      title: '25 EGP Off Fresh Dairy',
      description: 'Instant discount on milk, laban rayeb & yogurt.',
      points: 250,
      icon: Icons.discount_outlined,
    ),
    (
      id: 'reward_free_qashtouta',
      title: 'Free Qashtouta Lotus Cup',
      description: 'Claim a complimentary dessert cup with any order.',
      points: 350,
      icon: Icons.cake_outlined,
    ),
    (
      id: 'reward_cheese_discount',
      title: '15% Off Artisan Cheese',
      description: 'Save on aged Rumi, Domty Feta & Baladi Qishta.',
      points: 500,
      icon: Icons.card_giftcard_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final profile = context.select((AccountBloc bloc) => bloc.state.profile);
    final points = profile?.rewardsCount ?? 420;
    final tier = profile?.tierLabel ?? AppStrings.goldMemberTier;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text(AppStrings.rewardsTitle),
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
                        '$points Points',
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
          const Text(
            AppStrings.availableRewardsTitle,
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.md),
          ..._rewards.map((reward) {
            final redeemed = _redeemedIds.contains(reward.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: AppSpacing.avatarRadiusMd,
                      backgroundColor: AppColors.surfaceTint,
                      child: Icon(reward.icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reward.title, style: AppTypography.bodySemiBold),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(reward.description, style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${reward.points} pts',
                            style: AppTypography.overline.copyWith(
                              color: AppColors.accentAmber,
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
                                    'Redeemed "${reward.title}" successfully!',
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                      ),
                      child: Text(
                        redeemed
                            ? AppStrings.claimedLabel
                            : AppStrings.redeemLabel,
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
