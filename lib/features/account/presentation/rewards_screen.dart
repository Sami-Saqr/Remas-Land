import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';

/// Rewards screen displaying user points and redeemable test rewards.
class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  final Set<String> _redeemedIds = {};

  static const List<({String id, String title, String desc, int points, IconData icon})>
      _rewards = [
    (
      id: 'rew_1',
      title: 'Free Morning Delivery',
      desc: 'Valid on your next farm-fresh order before 10 AM.',
      points: 150,
      icon: Icons.local_shipping_outlined,
    ),
    (
      id: 'rew_2',
      title: '25 EGP Off Fresh Dairy',
      desc: 'Instant discount on milk, laban rayeb & yogurt.',
      points: 250,
      icon: Icons.discount_outlined,
    ),
    (
      id: 'rew_3',
      title: 'Free Qashtouta Lotus Cup',
      desc: 'Claim a complimentary dessert cup with any order.',
      points: 350,
      icon: Icons.cake_outlined,
    ),
    (
      id: 'rew_4',
      title: '15% Off Artisan Cheese',
      desc: 'Save on aged Rumi, Domty Feta & Baladi Qishta.',
      points: 500,
      icon: Icons.card_giftcard_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final points = profileAsync.value?.rewardsCount ?? 420;
    final tier = profileAsync.value?.tierLabel ?? 'Gold Member';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Rewards'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppRadii.radiusXl,
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.overlayWhite20,
                  child: Icon(Icons.stars_rounded,
                      color: AppColors.accentGold, size: 32),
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
                      const SizedBox(height: 4),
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
          const Text('Available Rewards', style: AppTypography.sectionTitle),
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
                      radius: 24,
                      backgroundColor: AppColors.surfaceTint,
                      child: Icon(reward.icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reward.title, style: AppTypography.bodySemiBold),
                          const SizedBox(height: 2),
                          Text(reward.desc, style: AppTypography.caption),
                          const SizedBox(height: 4),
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
                                      'Redeemed "${reward.title}" successfully!'),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                      ),
                      child: Text(redeemed ? 'Claimed' : 'Redeem'),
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
