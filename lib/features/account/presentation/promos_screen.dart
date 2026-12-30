import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/domain/cart_item_entity.dart';
import 'package:remas_land/features/cart/domain/promo_discount_type.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';

/// Displays available promo codes and vouchers with one-tap apply.
class PromosScreen extends StatelessWidget {
  const PromosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isArabic = context.isArabic;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.promosTitle),
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.status == CartStatus.error &&
              state.availablePromos.isEmpty) {
            return AppErrorView(
              onRetry: () => context.read<CartBloc>().add(const CartStarted()),
            );
          }
          if ((state.status == CartStatus.initial ||
                  state.status == CartStatus.loading) &&
              state.availablePromos.isEmpty) {
            return const AppLoadingView();
          }

          final promos = state.availablePromos;
          if (promos.isEmpty) {
            return AppEmptyView(
              title: strings.noPromosTitle,
              message: strings.noPromosMessage,
            );
          }

          return ListView.separated(
            padding: AppSpacing.cardPaddingLg,
            itemCount: promos.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final promo = promos[index];
              final discountText =
                  promo.resolvedDiscountType == PromoDiscountType.percent
                  ? strings.percentOffBadge(promo.discountValue)
                  : strings.amountOffBadge(
                      (promo.discountValue / AppConstants.piastersPerEgp)
                          .round(),
                    );

              return AppCard(
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: AppSpacing.avatarRadiusMd,
                      backgroundColor: colors.surfaceTint,
                      child: Icon(
                        Icons.local_offer_outlined,
                        color: colors.accentPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            promo.code,
                            style: AppTypography.sectionTitle.copyWith(
                              color: colors.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            promo.localizedDescription(isArabic),
                            style: AppTypography.caption.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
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
                              SnackBar(
                                content: Text(
                                  strings.copiedCodeNotice(promo.code),
                                ),
                              ),
                            );
                          },
                          child: Text(strings.copy),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            context.read<CartBloc>().add(
                              CartPromoApplied(promo.code),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.appliedPromoNotice(promo.code),
                                ),
                              ),
                            );
                            context.go(AppConstants.routeCart);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.brandPrimary,
                            foregroundColor: AppColors.onPrimary,
                          ),
                          child: Text(strings.apply),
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
