import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/notifications/data/models/app_notification_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotificationModel notification;
  final VoidCallback onTap;

  IconData _iconForCategory(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.bookingConfirmed:
        return IconsaxPlusBold.ticket;
      case NotificationCategory.arrivalExtended:
        return IconsaxPlusBold.timer_1;
      case NotificationCategory.gateEntry:
        return IconsaxPlusBold.car;
      case NotificationCategory.bookingCompleted:
        return IconsaxPlusBold.tick_circle;
      case NotificationCategory.bookingCancelled:
        return IconsaxPlusBold.close_circle;
      case NotificationCategory.promo:
        return IconsaxPlusBold.notification;
    }
  }

  Color _accentForCategory(
    NotificationCategory category,
    AppColorPalette palette,
  ) {
    switch (category) {
      case NotificationCategory.bookingConfirmed:
      case NotificationCategory.promo:
        return palette.brandPrimary;
      case NotificationCategory.arrivalExtended:
        return palette.accentWarning;
      case NotificationCategory.gateEntry:
      case NotificationCategory.bookingCompleted:
        return palette.accentAvailable;
      case NotificationCategory.bookingCancelled:
        return palette.accentDanger;
    }
  }

  String _formatRelativeTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final accent = _accentForCategory(notification.category, palette);
    final isUnread = !notification.isRead;

    return Material(
      color: isUnread
          ? palette.brandPrimary.withValues(alpha: 0.06)
          : palette.bgSurface,
      borderRadius: AppSpacing.cardBorderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.cardBorderRadius,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.cardBorderRadius,
            border: Border.all(
              color: isUnread
                  ? palette.brandPrimary.withValues(alpha: 0.35)
                  : palette.borderSubtle,
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Icon(
                    _iconForCategory(notification.category),
                    size: 20.r,
                    color: accent,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight:
                                  isUnread ? FontWeight.w700 : FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          _formatRelativeTime(notification.createdAt),
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        if (isUnread) ...[
                          SizedBox(width: 6.w),
                          Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: palette.brandPrimary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      notification.body,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        height: 1.4,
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
