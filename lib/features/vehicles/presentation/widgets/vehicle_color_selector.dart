import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VehicleColorSelectorCard extends StatelessWidget {
  const VehicleColorSelectorCard({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  final VehicleColor selectedColor;
  final ValueChanged<VehicleColor> onColorSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Vehicle Color', style: textTheme.titleSmall),
              Text(
                selectedColor.label,
                style: textTheme.labelMedium?.copyWith(
                  color: palette.brandPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 124.h,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: palette.bgPrimary,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: palette.borderSubtle, width: 1),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Image.asset(
                  selectedColor.assetPath,
                  key: ValueKey<VehicleColor>(selectedColor),
                  height: 90.h,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.standardGap),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: VehicleColor.values.map((color) {
              final isSelected = color == selectedColor;
              return GestureDetector(
                onTap: () => onColorSelected(color),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 36.w,
                  height: 36.w,
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? palette.brandPrimary
                          : AppColors.transparent,
                      width: 2.w,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.swatchColor,
                      border: Border.all(
                        color: palette.borderSubtle,
                        width: 1,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
