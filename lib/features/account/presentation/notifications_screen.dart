/// Notifications inbox screen with read/unread persistence, mark-all toggle,
/// and tap-to-read detail bottom sheet.
///
/// State: local read-ID set persisted in [PrefsService].
/// Edit card and detail sheet UI in `notification_card_widget.dart` and
/// `notification_sheets_widget.dart`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/widgets/notification_card_widget.dart';
import 'package:remas_land/features/account/presentation/widgets/notification_sheets_widget.dart';

/// Notifications screen matching Figma nodes 221:6645 (filled) and
/// 251:4874 (empty state).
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

  List<NotificationItem> _buildItems(bool isAr) => [
    NotificationItem(
      id: 'notif_order_confirmation',
      title: isAr ? 'تأكيد الطلب' : 'Order Confirmation',
      body: isAr ? 'تم إرسال طلبك بنجاح وجارٍ مراجعته من فريق التجهيز.' : 'You have submitted your order successfully and our team is preparing it.',
      timeAgo: isAr ? 'منذ دقيقتين' : '2 Min ago',
    ),
    NotificationItem(
      id: 'notif_shipping_update',
      title: isAr ? 'تحديث الشحن' : 'Shipping Update',
      body: isAr ? 'طلبك في الطريق ومن المتوقع وصوله غداً في الموعد المحدد.' : 'Your package is on its way and expected to arrive tomorrow on schedule.',
      timeAgo: isAr ? 'منذ ١٥ دقيقة' : '15 Min ago',
    ),
    NotificationItem(
      id: 'notif_delivery_scheduled',
      title: isAr ? 'تم جدولة التوصيل' : 'Delivery Scheduled',
      body: isAr
          ? 'طلبك خرج للتوصيل ومن المتوقع وصوله قبل ٦ مساءً اليوم.'
          : 'Your order is out for delivery and should arrive by 6 PM today.',
      timeAgo: isAr ? 'منذ ٣٢ دقيقة' : '32 Min ago',
    ),
    NotificationItem(
      id: 'notif_payment_received',
      title: isAr ? 'تم استلام الدفع' : 'Payment Received',
      body: isAr ? 'تمت معالجة عملية الدفع بنجاح وتم إصدار إيصال الطلب.' : 'Your payment has been processed successfully and your receipt is ready.',
      timeAgo: isAr ? 'منذ ساعة' : '1 Hour ago',
    ),
    NotificationItem(
      id: 'notif_package_received',
      title: isAr ? 'تم استلام الشحنة' : 'Package Received',
      body: isAr ? 'وصلت شحنتك إلى مركز التوزيع المحلي في حالة مبردة مثالية.' : 'Your parcel has arrived at the local distribution center in cold storage.',
      timeAgo: isAr ? 'منذ ساعة' : '1 Hour ago',
    ),
    NotificationItem(
      id: 'notif_order_confirmed',
      title: isAr ? 'تم تأكيد الطلب' : 'Order Confirmed',
      body: isAr ? 'استلمنا طلبك وجارٍ تجهيزه للشحن بأعلى معايير الجودة.' : "We've received your order and are preparing it for shipment with care.",
      timeAgo: isAr ? 'منذ ٣ ساعات' : '3 Hours ago',
    ),
    NotificationItem(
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

  void _toggleAll(List<NotificationItem> items) {
    final allRead = items.every((i) => _readIds.contains(i.id));
    setState(() {
      _readIds = allRead ? {} : items.map((i) => i.id).toSet();
    });
    _persistReadIds();
  }

  Future<void> _openNotification(NotificationItem item) async {
    _markAsRead(item.id);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationDetailSheetWidget(item: item),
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
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.inkPureBlack,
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
                  ? EmptyNotificationsViewWidget(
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
                        return NotificationCardWidget(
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
