import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketPassCard extends StatelessWidget {
  const TicketPassCard({
    super.key,
    required this.booking,
  });

  final BookingModel booking;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.onBrandPrimary,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: palette.borderSubtle, width: 1),
              ),
              child: QrImageView(
                data: 'CARHOUSE:${booking.id}:${booking.vehiclePlate}',
                size: 176.w,
                padding: EdgeInsets.zero,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.plateCharacters,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.plateCharacters,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Scan at smart gate if LPR is unavailable',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
          SizedBox(height: AppSpacing.standardGap),
          Divider(height: 1, color: palette.borderSubtle),
          SizedBox(height: AppSpacing.standardGap),
          _TicketDetailRow(
            label: 'Ticket ID',
            value: booking.id.toUpperCase(),
          ),
          SizedBox(height: 10.h),
          _TicketDetailRow(label: 'Garage', value: booking.garageName),
          SizedBox(height: 10.h),
          _TicketDetailRow(label: 'Parking Floor', value: booking.floorName),
          SizedBox(height: 10.h),
          _TicketDetailRow(
            label: 'Vehicle',
            value: '${booking.vehicleModel} • ${booking.vehiclePlate}',
          ),
          SizedBox(height: 10.h),
          _TicketDetailRow(
            label: 'Hourly Rate',
            value: '${booking.pricePerHour} EGP/hr',
          ),
          SizedBox(height: 10.h),
          _TicketDetailRow(
            label: 'Paid Deposit',
            value: '${booking.depositAmount} EGP',
            highlightValue: true,
          ),
        ],
      ),
    );
  }
}

class _TicketDetailRow extends StatelessWidget {
  const _TicketDetailRow({
    required this.label,
    required this.value,
    this.highlightValue = false,
  });

  final String label;
  final String value;
  final bool highlightValue;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: highlightValue ? palette.brandPrimary : palette.textPrimary,
              fontWeight: highlightValue ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
