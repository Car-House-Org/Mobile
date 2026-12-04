import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class MapGaragePreviewCard extends StatelessWidget {
  const MapGaragePreviewCard({
    super.key,
    required this.garage,
    required this.onCardTap,
    required this.onBookTap,
    required this.onDismiss,
  });

  final GarageModel garage;
  final VoidCallback onCardTap;
  final VoidCallback onBookTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFull = garage.isFull;

    return Container(
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: isDark ? 0.5 : 0.12),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onCardTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Row(
              children: [
                GarageImage(
                  imagePath: garage.imagePath,
                  isNetworkImage: garage.isNetworkImage,
                  width: 82.w,
                  height: 82.w,
                  borderRadius: BorderRadius.circular(12.r),
                  dimmed: isFull,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 82.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                garage.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Icon(
                              Icons.star_rounded,
                              size: 16.r,
                              color: AppColors.starRating,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              garage.rating.toStringAsFixed(1),
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            GestureDetector(
                              onTap: onDismiss,
                              behavior: HitTestBehavior.opaque,
                              child: Icon(
                                IconsaxPlusLinear.close_circle,
                                size: 18.r,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${garage.distanceKm.toStringAsFixed(1)} km',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6.w),
                              child: Text(
                                '•',
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                            Flexible(
                              flex: 2,
                              child: Text(
                                isFull
                                    ? 'Full'
                                    : '${garage.availableSpots} spots left',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: isFull
                                      ? palette.accentDanger
                                      : palette.accentAvailable,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${garage.pricePerHour} EGP/hr',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  color: palette.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            if (isFull)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.borderSubtle,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  'Full',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: palette.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            else
                              Material(
                                color: palette.brandPrimary,
                                borderRadius: BorderRadius.circular(8.r),
                                child: InkWell(
                                  onTap: onBookTap,
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 6.h,
                                    ),
                                    child: Text(
                                      'Book',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.onBrandPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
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
