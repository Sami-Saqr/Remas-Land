import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';

/// Immutable display model for an in-app notification entry.
class NotificationItem {
  const NotificationItem({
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

/// Interactive notification row card with unread indicator dot and accent bar.
class NotificationCardWidget extends StatelessWidget {
  const NotificationCardWidget({
    required this.item,
    required this.unread,
    required this.onTap,
    super.key,
  });

  final NotificationItem item;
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
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w500,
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
