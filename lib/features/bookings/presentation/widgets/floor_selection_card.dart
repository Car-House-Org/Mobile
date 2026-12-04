import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class FloorSelectionCard extends StatelessWidget {
  const FloorSelectionCard({
    super.key,
    required this.floor,
    required this.isSelected,
    required this.onTap,
  });

  final FloorModel floor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isFull = floor.isFull;

    final Color statusColor;
    if (isFull) {
      statusColor = palette.accentDanger;
    } else if (floor.availableSpots <= 3) {
      statusColor = palette.accentWarning;
    } else {
      statusColor = palette.accentAvailable;
    }

    final borderColor = isSelected ? palette.brandPrimary : palette.borderSubtle;
    final backgroundColor = isSelected
        ? palette.brandPrimary.withValues(alpha: 0.08)
        : palette.bgSurface;

    return Opacity(
      opacity: isFull ? 0.55 : 1.0,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: isFull ? null : onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? palette.brandPrimary.withValues(alpha: 0.14)
                            : palette.bgPrimary,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Center(
                        child: Icon(
                          IconsaxPlusLinear.layer,
                          size: 20.r,
                          color: isFull
                              ? palette.textSecondary
                              : palette.brandPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        floor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: isFull
                              ? palette.textSecondary
                              : palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        isFull
                            ? 'Full'
                            : '${floor.availableSpots} / ${floor.totalSpots} spots',
                        style: textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!isFull) ...[
                      SizedBox(width: 10.w),
                      Icon(
                        isSelected
                            ? IconsaxPlusBold.tick_circle
                            : IconsaxPlusLinear.record,
                        size: 20.r,
                        color: isSelected
                            ? palette.brandPrimary
                            : palette.textSecondary,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 10.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100.r),
                  child: LinearProgressIndicator(
                    value: floor.occupancyRatio.clamp(0.0, 1.0),
                    minHeight: 5.h,
                    backgroundColor: palette.borderSubtle,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
