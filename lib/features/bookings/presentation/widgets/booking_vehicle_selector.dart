import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/tinted_car_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class BookingVehicleSelector extends StatelessWidget {
  const BookingVehicleSelector({
    super.key,
    required this.vehicles,
    required this.selectedVehicleId,
    required this.onSelectVehicle,
    required this.onAddVehicle,
  });

  final List<VehicleModel> vehicles;
  final String? selectedVehicleId;
  final ValueChanged<VehicleModel> onSelectVehicle;
  final VoidCallback onAddVehicle;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Select Vehicle',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            SizedBox(width: 8.w),
            TextButton(
              onPressed: onAddVehicle,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                '+ Add',
                style: textTheme.labelMedium?.copyWith(
                  color: palette.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        if (vehicles.isEmpty)
          Material(
            color: palette.bgSurface,
            borderRadius: BorderRadius.circular(14.r),
            child: InkWell(
              onTap: onAddVehicle,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: palette.borderSubtle, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(
                      IconsaxPlusLinear.car,
                      size: 22.r,
                      color: palette.brandPrimary,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        'Add a vehicle to continue',
                        style: textTheme.titleSmall?.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      IconsaxPlusLinear.arrow_right_3,
                      size: 18.r,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...List.generate(vehicles.length, (index) {
            final vehicle = vehicles[index];
            final isSelected = vehicle.id == selectedVehicleId;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index < vehicles.length - 1 ? 10.h : 0,
              ),
              child: Material(
                color: isSelected
                    ? palette.brandPrimary.withValues(alpha: 0.08)
                    : palette.bgSurface,
                borderRadius: BorderRadius.circular(14.r),
                child: InkWell(
                  onTap: () => onSelectVehicle(vehicle),
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: isSelected
                            ? palette.brandPrimary
                            : palette.borderSubtle,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 36.h,
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                            color: palette.bgPrimary,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: TintedCarPreview(
                            colorValue: vehicle.colorValue,
                            width: 48.w,
                            height: 28.h,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vehicle.model,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                vehicle.formattedPlate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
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
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
