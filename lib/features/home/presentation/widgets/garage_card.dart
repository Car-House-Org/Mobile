import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class GarageCard extends StatelessWidget {
  const GarageCard({
    super.key,
    required this.garage,
    required this.onCardTap,
    required this.onBookTap,
  });

  final GarageModel garage;
  final VoidCallback onCardTap;
  final VoidCallback onBookTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isFull = garage.isFull;

    return Material(
      color: palette.bgSurface,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onCardTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          child: Row(
            children: [
              GarageImage(
                imagePath: garage.imagePath,
                isNetworkImage: garage.isNetworkImage,
                width: 88.w,
                height: 88.w,
                borderRadius: BorderRadius.circular(12.r),
                dimmed: isFull,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 88.w),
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
                          SizedBox(width: 8.w),
                          Icon(
                            IconsaxPlusBold.star_1,
                            size: 14.r,
                            color: AppColors.starRating,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            garage.rating.toStringAsFixed(1),
                            style: textTheme.labelSmall?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${garage.distanceKm} km',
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
                          _CompactBookButton(
                            isFull: isFull,
                            onPressed: onBookTap,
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
    );
  }
}

class _CompactBookButton extends StatelessWidget {
  const _CompactBookButton({
    required this.isFull,
    required this.onPressed,
  });

  final bool isFull;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    if (isFull) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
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
      );
    }

    return Material(
      color: palette.brandPrimary,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
          child: Text(
            'Book',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.onBrandPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
