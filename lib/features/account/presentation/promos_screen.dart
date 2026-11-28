import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';

/// Displays available promo codes and vouchers with one-tap apply.
class PromosScreen extends ConsumerWidget {
  const PromosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promosAsync = ref.watch(availablePromosProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Promo Codes & Vouchers'),
      ),
      body: promosAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(availablePromosProvider),
        ),
        data: (promos) {
          if (promos.isEmpty) {
            return const AppEmptyView(
              title: 'No promo codes right now',
              message: 'Check back soon for fresh Remas Land offers.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: promos.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final promo = promos[index];
              final discountText = promo.discountType == 'percent'
                  ? '${promo.discountValue}% OFF'
                  : '${(promo.discountValue / 100).round()} EGP OFF';

              return AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.surfaceTint,
                      child: Icon(Icons.local_offer_outlined,
                          color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(promo.code, style: AppTypography.sectionTitle),
                          const SizedBox(height: 2),
                          Text(promo.description, style: AppTypography.caption),
                          const SizedBox(height: 4),
                          AppBadge(
                            label: discountText,
                            tone: AppBadgeTone.amber,
                            pill: true,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: promo.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Copied ${promo.code}')),
                            );
                          },
                          child: const Text('Copy'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await ref
                                .read(cartRepositoryProvider)
                                .applyPromoCode(promo.code);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Applied ${promo.code} to your cart'),
                                ),
                              );
                              context.go(AppConstants.routeCart);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                          ),
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
