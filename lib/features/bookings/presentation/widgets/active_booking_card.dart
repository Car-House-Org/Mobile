import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ActiveBookingCard extends StatelessWidget {
  const ActiveBookingCard({
    super.key,
    required this.booking,
    required this.onViewTicket,
  });

  final BookingModel booking;
  final VoidCallback onViewTicket;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final Color statusColor;
    final String statusLabel;
    switch (booking.status) {
      case BookingStatus.confirmed:
        statusColor = palette.accentWarning;
        statusLabel = 'Confirmed';
      case BookingStatus.active:
        statusColor = palette.accentAvailable;
        statusLabel = 'Active';
      case BookingStatus.error:
        statusColor = palette.accentDanger;
        statusLabel = 'Issue';
      case BookingStatus.completed:
      case BookingStatus.cancelled:
        statusColor = palette.textSecondary;
        statusLabel = 'Closed';
    }

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(
          color: statusColor.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Icon(
                    IconsaxPlusBold.ticket,
                    size: 20.r,
                    color: statusColor,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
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
                      booking.floorName,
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
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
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
          SizedBox(height: AppSpacing.standardGap),
          Divider(height: 1, color: palette.borderSubtle),
          SizedBox(height: AppSpacing.standardGap),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vehicle',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${booking.vehicleModel} • ${booking.vehiclePlate}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Deposit / Rate',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${booking.depositAmount} EGP • ${booking.pricePerHour}/hr',
                    style: textTheme.titleSmall?.copyWith(
                      color: palette.brandPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: AppSpacing.standardGap),
          CustomPrimaryButton(
            text: 'View Ticket & QR',
            trailingIcon: IconsaxPlusLinear.scan,
            onPressed: onViewTicket,
          ),
        ],
      ),
    );
  }
}
