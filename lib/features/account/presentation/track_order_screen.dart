import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/utils/formatters.dart';
import 'package:remas_land/core/widgets/widgets.dart';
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
    final products = context.select((CatalogBloc b) => b.state.allProducts);
    final productsById = {for (final p in products) p.id: p};
    final totalEgp =
        (order.totalPiasters / AppConstants.piastersPerEgp).toStringAsFixed(2);
    final subtotalEgp =
        (order.subtotalPiasters / AppConstants.piastersPerEgp)
            .toStringAsFixed(2);
    final step = _activeStep;

    final isAr = context.isArabic;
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
    final currency = context.strings.currencyCode;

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
                    // Status Timeline card
                    _BorderedCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isAr ? 'الحالة' : 'Status',
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 13,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.authGreen300,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Text(
                                  order.status == 'delivered'
                                      ? (isAr ? 'تم التوصيل' : 'Delivered')
                                      : (isAr
                                          ? 'في الطريق للتوصيل'
                                          : 'Out for Delivery'),
                                  style: AppTypography.micro.copyWith(
                                    fontSize: 10,
                                    color: AppColors.figmaBg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          for (int i = 0; i < steps.length; i++)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      margin: const EdgeInsets.only(top: 3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: i <= step
                                            ? AppColors.authGreen500
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: i <= step
                                              ? AppColors.authGreen500
                                              : AppColors.authGreen200,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    if (i < steps.length - 1)
                                      Container(
                                        width: 1.5,
                                        height: 30,
                                        color: i < step
                                            ? AppColors.authGreen500
                                            : AppColors.authGreen200,
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          steps[i].title,
                                          style: AppTypography.bodySemiBold
                                              .copyWith(
                                            fontSize: 12.5,
                                            color: isDark
                                                ? colors.inkPrimary
                                                : AppColors.inkPureBlack,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          steps[i].time,
                                          style: AppTypography.micro.copyWith(
                                            fontSize: 10,
                                            color: isDark
                                                ? colors.inkMuted
                                                : AppColors.authGreen300,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Items card
                    _BorderedCard(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isAr ? 'المنتجات' : 'Items',
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 13,
                                  color: isDark
                                      ? colors.inkPrimary
                                      : AppColors.inkPureBlack,
                                ),
                              ),
                              Text(
                                context.strings.itemsCountLabel(order.items.length),
                                style: AppTypography.micro.copyWith(
                                  fontSize: 11,
                                  color: AppColors.authGreen300,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          for (final item in order.items) ...[
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: AppProductImage(
                                      imagePath:
                                          productsById[item.productId]
                                              ?.imageAsset ??
                                          AppAssets.prodBuffaloMilk,
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.localizedProductName(isAr),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            AppTypography.bodySemiBold.copyWith(
                                          fontSize: 12.5,
                                          color: isDark
                                              ? colors.inkPrimary
                                              : AppColors.inkPureBlack,
                                        ),
                                      ),
                                      Text(
                                        '${item.localizedUnitLabel(isAr)} • ${isAr ? 'الكمية × ${item.quantity}' : 'qty × ${item.quantity}'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.micro.copyWith(
                                          fontSize: 10,
                                          color: AppColors.authGreen300,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  (item.unitPricePiasters *
                                          item.quantity /
                                          AppConstants.piastersPerEgp)
                                      .toStringAsFixed(2),
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 12.5,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.inkPureBlack,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.authGreen200
                                    .withValues(alpha: 0.6),
                                width: 0.7,
                              ),
                            ),
                            child: Column(
                              children: [
                                _MiniRow(
                                  context.strings.subtotalLabel,
                                  '$subtotalEgp $currency',
                                ),
                                const SizedBox(height: 6),
                                _MiniRow(
                                  isAr ? 'الشحن' : 'Shipping',
                                  isAr ? 'مجاني' : 'Free',
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    color: AppColors.authGreen200
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                _MiniRow(
                                  context.strings.totalLabel,
                                  '$totalEgp $currency',
                                  bold: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isAr ? 'مندوب التوصيل' : 'Your courier',
                      style: AppTypography.bodySemiBold.copyWith(
                        fontSize: 13,
                        color:
                            isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _BorderedCard(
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
                    _BorderedCard(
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

class _BorderedCard extends StatelessWidget {
  const _BorderedCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? colors.border : AppColors.authGreen200,
          width: 0.7,
        ),
      ),
      child: child,
    );
  }
}

class _MiniRow extends StatelessWidget {
  const _MiniRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11.5,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            color: isDark ? colors.inkMuted : AppColors.authGreen300,
          ),
        ),
        Text(
          value,
          style: AppTypography.bodySemiBold.copyWith(
            fontSize: bold ? 13 : 12,
            color: isDark ? colors.inkPrimary : AppColors.authGreen500,
          ),
        ),
      ],
    );
  }
}
