import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';

/// Displays available promo codes and vouchers with one-tap apply.
class PromosScreen extends StatelessWidget {
  const PromosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text(AppStrings.promosTitle),
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.status == CartStatus.error &&
              state.availablePromos.isEmpty) {
            return AppErrorView(
              onRetry: () =>
                  context.read<CartBloc>().add(const CartStarted()),
            );
          }
          if ((state.status == CartStatus.initial ||
                  state.status == CartStatus.loading) &&
              state.availablePromos.isEmpty) {
            return const AppLoadingView();
          }

          final promos = state.availablePromos;
          if (promos.isEmpty) {
            return const AppEmptyView(
              title: AppStrings.noPromosTitle,
              message: AppStrings.noPromosMessage,
            );
          }

          return ListView.separated(
            padding: AppSpacing.cardPaddingLg,
            itemCount: promos.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final promo = promos[index];
              final discountText = promo.discountType == 'percent'
                  ? '${promo.discountValue}% OFF'
                  : '${(promo.discountValue / AppConstants.piastersPerEgp).round()} ${AppStrings.currencyCode} OFF';

              return AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: AppSpacing.avatarRadiusMd,
                      backgroundColor: AppColors.surfaceTint,
                      child: Icon(
                        Icons.local_offer_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(promo.code, style: AppTypography.sectionTitle),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(promo.description, style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.xs),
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
                          child: const Text(AppStrings.copy),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            context
                                .read<CartBloc>()
                                .add(CartPromoApplied(promo.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('Applied ${promo.code} to your cart'),
                              ),
                            );
                            context.go(AppConstants.routeCart);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                          ),
                          child: const Text(AppStrings.apply),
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
