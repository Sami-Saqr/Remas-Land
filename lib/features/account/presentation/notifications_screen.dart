import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/widgets/widgets.dart';

/// Notifications screen matching Figma nodes 221:6645 (filled) and
/// 251:4874 (empty state).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_NotificationItem> _items = [
    const _NotificationItem(
      title: 'Order Confirmation',
      body: 'you have submitted your order successful',
      timeAgo: '2 Min ago',
      unread: true,
    ),
    const _NotificationItem(
      title: 'Shipping Update',
      body: 'your package is on its way and expected to arrive tomorrow',
      timeAgo: '15 Min ago',
      unread: false,
    ),
    const _NotificationItem(
      title: 'Delivery Scheduled',
      body: 'your order is out for delivery and should arrive by 6 PM',
      timeAgo: '32 Min ago',
      unread: false,
    ),
    const _NotificationItem(
      title: 'Payment Received',
      body: 'your payment has been processed successfully',
      timeAgo: '1 Hour ago',
      unread: true,
    ),
    const _NotificationItem(
      title: 'Package Received',
      body: 'your parcel has arrived at the local distribution center',
      timeAgo: '1 Hour ago',
      unread: false,
    ),
    const _NotificationItem(
      title: 'Order Confirmed',
      body: "we've received your order and are preparing it for shipment",
      timeAgo: '3 Hours ago',
      unread: false,
    ),
    const _NotificationItem(
      title: 'Shipment Delayed',
      body:
          "your delivery is taking longer than expected; we'll share an updated estimate soon",
      timeAgo: 'Yesterday',
      unread: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            const SizedBox(height: 6),
            Text(
              'Notification',
              style: AppTypography.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _items.isEmpty
                  ? _EmptyNotificationsView(
                      onTurnOnAlerts: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Offer alerts enabled!'),
                          ),
                        );
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 36),
                      itemCount: _items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return _NotificationCard(item: item);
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
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.unread,
  });

  final String title;
  final String body;
  final String timeAgo;
  final bool unread;
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final _NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: item.unread
            ? (isDark ? colors.surfaceTint : AppColors.figmaCardBg)
            : (isDark ? colors.surface : Colors.transparent),
        borderRadius: BorderRadius.circular(14),
        border: item.unread
            ? const Border(
                left: BorderSide(color: AppColors.authGreen500, width: 3.5),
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
              Icons.error_outline_rounded,
              size: 18,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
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
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.authGreen500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: AppColors.authGreen500,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.timeAgo,
                          style: AppTypography.micro.copyWith(
                            fontSize: 10,
                            color: isDark
                                ? colors.inkMuted
                                : AppColors.authGreen500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.body,
                  style: AppTypography.micro.copyWith(
                    fontSize: 11,
                    height: 1.35,
                    color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                  ),
                ),
              ],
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
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),
          Text(
            'No Notification Yet',
            style: AppTypography.sectionTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Order updates and offers will show up here. we only send what is worth reading',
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
                'Turn on offers alerts',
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
