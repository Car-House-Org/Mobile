import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/utils/date_formatter.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookingHistoryCard extends StatelessWidget {
  const BookingHistoryCard({
    super.key,
    required this.booking,
    required this.onBookAgain,
  });

  final BookingModel booking;
  final VoidCallback onBookAgain;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isCompleted = booking.status == BookingStatus.completed;
    final statusColor =
        isCompleted ? palette.accentAvailable : palette.accentDanger;
    final statusLabel = isCompleted ? 'Completed' : 'Cancelled';

    final DateTime? enteredAt = booking.enteredAt;
    final DateTime? exitedAt = booking.exitedAt;
    final String? stayedDuration =
        (isCompleted && enteredAt != null && exitedAt != null)
            ? DateFormatter.formatStayedDuration(
                exitedAt.difference(enteredAt),
              )
            : null;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.garageName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${booking.floorName} • ${booking.vehiclePlate}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  statusLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Divider(height: 1, color: palette.borderSubtle),
          SizedBox(height: 10.h),
          if (isCompleted) ...[
            Text(
              'Booked: ${DateFormatter.formatDateTime(booking.createdAt)}',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            if (enteredAt != null && exitedAt != null) ...[
              SizedBox(height: 4.h),
              Text(
                'Entry: ${DateFormatter.formatTime12h(enteredAt)}  •  Exit: ${DateFormatter.formatTime12h(exitedAt)}',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
            if (stayedDuration != null) ...[
              SizedBox(height: 4.h),
              Text(
                'Duration: $stayedDuration',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${booking.finalAmount ?? booking.totalCost} EGP',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: palette.brandPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                _BookAgainButton(onPressed: onBookAgain),
              ],
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormatter.formatDateTime(
                      booking.cancelledAt ?? booking.createdAt,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                _BookAgainButton(onPressed: onBookAgain),
              ],
            ),
        ],
      ),
    );
  }
}

class _BookAgainButton extends StatelessWidget {
  const _BookAgainButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.brandPrimary,
        side: BorderSide(color: palette.brandPrimary, width: 1),
        minimumSize: Size(0, 36.h),
        padding: EdgeInsets.symmetric(
          horizontal: 14.w,
          vertical: 6.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      child: Text(
        'Book Again',
        style: textTheme.labelSmall?.copyWith(
          color: palette.brandPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
