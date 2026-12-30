/// Order tracking screen showing delivery status timeline, ordered items,
/// courier info, and delivery address.
///
/// State: receives [OrderEntity], reads [CatalogBloc] for product thumbnails.
/// Edit timeline and item breakdown cards in `track_order_cards_widget.dart`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/utils/formatters.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/widgets/track_order_cards_widget.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';

/// Track Order screen matching Figma node 268:4431.
class TrackOrderScreen extends StatelessWidget {
  const TrackOrderScreen({required this.order, super.key});

  final OrderEntity order;

  int get _activeStep {
    return switch (order.status) {
      'delivered' => 3,
      'on_the_way' => 2,
      'preparing' => 1,
      _ => 2,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final products = context.select((CatalogBloc b) => b.state.allProducts);
    final productsById = {for (final p in products) p.id: p};
    final totalEgp = (order.totalPiasters / AppConstants.piastersPerEgp)
        .toStringAsFixed(2);
    final subtotalEgp = (order.subtotalPiasters / AppConstants.piastersPerEgp)
        .toStringAsFixed(2);
    final created = order.createdAt;
    final steps = [
      (
        title: isAr ? 'تم استلام الطلب' : 'Order placed',
        time: AppFormatters.formatShortDateTime(created, isArabic: isAr),
      ),
      (
        title: isAr ? 'جارٍ التجهيز' : 'Preparing',
        time: AppFormatters.formatShortDateTime(
          created.add(const Duration(minutes: 10)),
          isArabic: isAr,
        ),
      ),
      (
        title: isAr ? 'في الطريق للتوصيل' : 'Out for delivery',
        time: AppFormatters.formatShortDateTime(
          created.add(const Duration(minutes: 25)),
          isArabic: isAr,
        ),
      ),
      (
        title: isAr ? 'تم التوصيل' : 'Delivered',
        time: AppFormatters.formatShortDateTime(
          created.add(const Duration(minutes: 45)),
          isArabic: isAr,
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            children: [
              const AppBrandHeader(showBackButton: true),
              const SizedBox(height: 6),
              Text(
                isAr
                    ? 'رقم الطلب : ${order.orderNumber}'
                    : 'Order ID : ${order.orderNumber}',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 15,
                  color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrackOrderTimelineCard(
                      orderStatus: order.status,
                      activeStep: _activeStep,
                      steps: steps,
                    ),
                    const SizedBox(height: 12),
                    TrackOrderItemsCard(
                      order: order,
                      productsById: productsById,
                      subtotalText: subtotalEgp,
                      totalText: totalEgp,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr ? 'مندوب التوصيل' : 'Your courier',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 13,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TrackOrderBorderedCard(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.authGreen500,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              isAr ? 'م س' : 'MS',
                              style: AppTypography.bodySemiBold.copyWith(
                                color: AppColors.figmaBg,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAr ? 'محمود س.' : 'Mahmoud s.',
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 13,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.inkPureBlack,
                                  ),
                                ),
                                Text(
                                  isAr
                                      ? 'سيارة ريماس . تقييم ٤.٩'
                                      : 'remas van . 4.9 rating',
                                  style: AppTypography.micro.copyWith(
                                    fontSize: 10,
                                    color: AppColors.authGreen300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isAr
                                        ? 'جارٍ الاتصال بالمندوب 15446...'
                                        : 'Calling courier 15446...',
                                  ),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.phone_outlined,
                              size: 15,
                              color: isDark
                                  ? colors.inkPrimary
                                  : AppColors.authGreen500,
                            ),
                            label: Text(
                              isAr ? 'اتصال' : 'Call',
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? colors.inkPrimary
                                    : AppColors.authGreen500,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppColors.authGreen200,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TrackOrderBorderedCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                context.strings.deliveryAddressTitle,
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 13,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    context.push(AppConstants.routeAddresses),
                                child: Text(
                                  isAr ? 'تعديل' : 'Edit',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.authGreen300,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            order.addressSummary,
                            style: AppTypography.micro.copyWith(
                              fontSize: 11,
                              color: isDark
                                  ? colors.inkSecondary
                                  : AppColors.authGreen300,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.strings.localizedPaymentMethod(
                              order.paymentMethod,
                            ),
                            style: AppTypography.micro.copyWith(
                              fontSize: 10.5,
                              color: isDark
                                  ? colors.inkMuted
                                  : AppColors.authGreen300,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
