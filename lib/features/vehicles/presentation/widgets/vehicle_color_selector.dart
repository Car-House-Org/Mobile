import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/tinted_car_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VehicleColorSelectorCard extends StatelessWidget {
  const VehicleColorSelectorCard({
    super.key,
    required this.selectedColorValue,
    required this.selectedColorName,
    required this.onColorSelected,
  });

  final int selectedColorValue;
  final String selectedColorName;
  final void Function(int colorValue, String colorName) onColorSelected;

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
              Expanded(
                child: Text(
                  'Vehicle Color',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                selectedColorName,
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
              child: TintedCarPreview(
                colorValue: selectedColorValue,
                height: 90.h,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.standardGap),
          SizedBox(
            height: 54.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: VehicleColorPreset.presets.length,
              separatorBuilder: (context, index) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final preset = VehicleColorPreset.presets[index];
                final isSelected = preset.colorValue == selectedColorValue;

                return Center(
                  child: GestureDetector(
                    onTap: () =>
                        onColorSelected(preset.colorValue, preset.name),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 42.w,
                      height: 42.w,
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
                          color: preset.color,
                          border: Border.all(
                            color: palette.borderSubtle,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
