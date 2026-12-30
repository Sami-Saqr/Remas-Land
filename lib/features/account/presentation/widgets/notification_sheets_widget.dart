import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/features/account/presentation/widgets/notification_card_widget.dart';

/// Bottom sheet displaying the full body of a tapped [NotificationItem].
class NotificationDetailSheetWidget extends StatelessWidget {
  const NotificationDetailSheetWidget({required this.item, super.key});

  final NotificationItem item;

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

/// Empty-state illustration shown when there are no notifications.
class EmptyNotificationsViewWidget extends StatelessWidget {
  const EmptyNotificationsViewWidget({required this.onTurnOnAlerts, super.key});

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
