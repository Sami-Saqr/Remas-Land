import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// Notifications screen matching Figma nodes 221:6645 (filled) and
/// 251:4874 (empty state), with mark-all-as-read and tap-to-read detail sheet.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Set<String> _readIds = {};

  @override
  void initState() {
    super.initState();
    _readIds = context.read<PrefsService>().getReadNotificationIds();
  }

  List<_NotificationItem> _buildItems(bool isAr) => [
    _NotificationItem(
      id: 'notif_order_confirmation',
      title: isAr ? 'تأكيد الطلب' : 'Order Confirmation',
      body: isAr
          ? 'تم إرسال طلبك بنجاح وجارٍ مراجعته من فريق التجهيز.'
          : 'You have submitted your order successfully and our team is preparing it.',
      timeAgo: isAr ? 'منذ دقيقتين' : '2 Min ago',
    ),
    _NotificationItem(
      id: 'notif_shipping_update',
      title: isAr ? 'تحديث الشحن' : 'Shipping Update',
      body: isAr
          ? 'طلبك في الطريق ومن المتوقع وصوله غداً في الموعد المحدد.'
          : 'Your package is on its way and expected to arrive tomorrow on schedule.',
      timeAgo: isAr ? 'منذ ١٥ دقيقة' : '15 Min ago',
    ),
    _NotificationItem(
      id: 'notif_delivery_scheduled',
      title: isAr ? 'تم جدولة التوصيل' : 'Delivery Scheduled',
      body: isAr
          ? 'طلبك خرج للتوصيل ومن المتوقع وصوله قبل ٦ مساءً اليوم.'
          : 'Your order is out for delivery and should arrive by 6 PM today.',
      timeAgo: isAr ? 'منذ ٣٢ دقيقة' : '32 Min ago',
    ),
    _NotificationItem(
      id: 'notif_payment_received',
      title: isAr ? 'تم استلام الدفع' : 'Payment Received',
      body: isAr
          ? 'تمت معالجة عملية الدفع بنجاح وتم إصدار إيصال الطلب.'
          : 'Your payment has been processed successfully and your receipt is ready.',
      timeAgo: isAr ? 'منذ ساعة' : '1 Hour ago',
    ),
    _NotificationItem(
      id: 'notif_package_received',
      title: isAr ? 'تم استلام الشحنة' : 'Package Received',
      body: isAr
          ? 'وصلت شحنتك إلى مركز التوزيع المحلي في حالة مبردة مثالية.'
          : 'Your parcel has arrived at the local distribution center in cold storage.',
      timeAgo: isAr ? 'منذ ساعة' : '1 Hour ago',
    ),
    _NotificationItem(
      id: 'notif_order_confirmed',
      title: isAr ? 'تم تأكيد الطلب' : 'Order Confirmed',
      body: isAr
          ? 'استلمنا طلبك وجارٍ تجهيزه للشحن بأعلى معايير الجودة.'
          : "We've received your order and are preparing it for shipment with care.",
      timeAgo: isAr ? 'منذ ٣ ساعات' : '3 Hours ago',
    ),
    _NotificationItem(
      id: 'notif_shipment_delayed',
      title: isAr ? 'تأخير بسيط في التوصيل' : 'Shipment Delayed',
      body: isAr
          ? 'التوصيل يستغرق وقتاً أطول قليلاً؛ سنشاركك موعداً محدثاً قريباً.'
          : "Your delivery is taking longer than expected; we'll share an updated estimate soon.",
      timeAgo: isAr ? 'أمس' : 'Yesterday',
    ),
  ];

  void _persistReadIds() {
    context.read<PrefsService>().setReadNotificationIds(_readIds);
  }

  void _markAsRead(String id) {
    if (_readIds.contains(id)) return;
    setState(() => _readIds = {..._readIds, id});
    _persistReadIds();
  }

  void _toggleAll(List<_NotificationItem> items) {
    final allRead = items.every((i) => _readIds.contains(i.id));
    setState(() {
      _readIds = allRead ? {} : items.map((i) => i.id).toSet();
    });
    _persistReadIds();
  }

  Future<void> _openNotification(_NotificationItem item) async {
    _markAsRead(item.id);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NotificationDetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final items = _buildItems(isAr);
    final hasUnread = items.any((i) => !_readIds.contains(i.id));

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isAr ? 'الإشعارات' : 'Notification',
                    style: AppTypography.sectionTitle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                    ),
                  ),
                  if (items.isNotEmpty)
                    TextButton(
                      onPressed: () => _toggleAll(items),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        hasUnread
                            ? (isAr ? 'تحديد الكل كمقروء' : 'Mark all as read')
                            : (isAr
                                  ? 'تحديد الكل كغير مقروء'
                                  : 'Mark all as unread'),
                        style: AppTypography.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: hasUnread
                              ? (isDark
                                    ? colors.inkPrimary
                                    : AppColors.authGreen500)
                              : (isDark
                                    ? colors.inkMuted
                                    : AppColors.authGreen300),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: items.isEmpty
                  ? _EmptyNotificationsView(
                      onTurnOnAlerts: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isAr
                                  ? 'تم تفعيل تنبيهات العروض!'
                                  : 'Offer alerts enabled!',
                            ),
                          ),
                        );
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 36),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final unread = !_readIds.contains(item.id);
                        return _NotificationCard(
                          item: item,
                          unread: unread,
                          onTap: () => _openNotification(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem {
  const _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.unread,
    required this.onTap,
  });

  final _NotificationItem item;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: unread
              ? (isDark ? colors.surfaceTint : AppColors.figmaCardBg)
              : (isDark ? colors.surface : Colors.transparent),
          borderRadius: BorderRadius.circular(14),
          border: unread
              ? const BorderDirectional(
                  start: BorderSide(color: AppColors.authGreen500, width: 3.5),
                )
              : Border.all(
                  color: isDark
                      ? colors.border
                      : AppColors.authGreen200.withValues(alpha: 0.7),
                  width: 0.7,
                ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: isDark
                    ? colors.surface
                    : AppColors.authGreen200.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                unread
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                size: 18,
                color: unread
                    ? (isDark ? colors.inkPrimary : AppColors.authGreen500)
                    : (isDark ? colors.inkMuted : AppColors.authGreen300),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 12.5,
                            fontWeight:
                                unread ? FontWeight.w700 : FontWeight.w500,
                            color: unread
                                ? (isDark
                                      ? colors.inkPrimary
                                      : AppColors.authGreen500)
                                : (isDark
                                      ? colors.inkSecondary
                                      : AppColors.authGreen300),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (unread) ...[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.authGreen500,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            item.timeAgo,
                            style: AppTypography.micro.copyWith(
                              fontSize: 10,
                              color: isDark
                                  ? colors.inkMuted
                                  : (unread
                                        ? AppColors.authGreen500
                                        : AppColors.authGreen300),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.micro.copyWith(
                      fontSize: 11,
                      height: 1.35,
                      color: isDark
                          ? colors.inkSecondary
                          : AppColors.authGreen300,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationDetailSheet extends StatelessWidget {
  const _NotificationDetailSheet({required this.item});

  final _NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : AppColors.onPrimary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.authGreen100,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.authGreen200.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.notifications_rounded,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.inkPureBlack,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.timeAgo,
                      style: AppTypography.micro.copyWith(
                        fontSize: 10.5,
                        color: AppColors.authGreen300,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            item.body,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.5,
              height: 1.5,
              color: isDark ? colors.inkSecondary : AppColors.authGreen500,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.authGreen500,
                foregroundColor: AppColors.figmaBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 0,
              ),
              child: Text(
                isAr ? 'حسناً' : 'Close',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 13.5,
                  color: AppColors.figmaBg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNotificationsView extends StatelessWidget {
  const _EmptyNotificationsView({required this.onTurnOnAlerts});

  final VoidCallback onTurnOnAlerts;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            AppAssets.notificationEmptyIllustration,
            height: 210,
            cacheWidth: 630,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),
          Text(
            context.isArabic ? 'لا توجد إشعارات بعد' : 'No Notification Yet',
            style: AppTypography.sectionTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.isArabic
                ? 'ستظهر هنا تحديثات الطلبات والعروض. نرسل لك الأهم فقط'
                : 'Order updates and offers will show up here. we only send what is worth reading',
            textAlign: TextAlign.center,
            style: AppTypography.micro.copyWith(
              fontSize: 10.5,
              color: isDark ? colors.inkMuted : AppColors.authGreen300,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: onTurnOnAlerts,
              style: OutlinedButton.styleFrom(
                backgroundColor: isDark ? colors.surface : AppColors.onPrimary,
                side: BorderSide(
                  color: AppColors.authGreen200.withValues(alpha: 0.6),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                context.isArabic
                    ? 'تفعيل تنبيهات العروض'
                    : 'Turn on offers alerts',
                style: AppTypography.bodySemiBold.copyWith(
                  fontSize: 13,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
