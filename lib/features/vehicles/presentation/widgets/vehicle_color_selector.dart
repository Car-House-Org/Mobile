import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/custom_color_picker_sheet.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/tinted_car_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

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

  Future<void> _openCustomPicker(BuildContext context) async {
    final picked = await showCustomColorPickerSheet(
      context,
      initialColorValue: selectedColorValue,
    );
    if (picked != null) {
      onColorSelected(picked, 'Custom');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isCustomSelected =
        selectedColorName == 'Custom' ||
        !VehicleColorPreset.isPresetValue(selectedColorValue);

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
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            alignment: WrapAlignment.spaceBetween,
            children: [
              ...VehicleColorPreset.presets.map((preset) {
                final isSelected =
                    !isCustomSelected && preset.colorValue == selectedColorValue;
                return GestureDetector(
                  onTap: () => onColorSelected(preset.colorValue, preset.name),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 38.w,
                    height: 38.w,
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
                );
              }),
              GestureDetector(
                onTap: () => _openCustomPicker(context),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 38.w,
                  height: 38.w,
                  padding: EdgeInsets.all(2.5.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: AppColors.hueSpectrumColors,
                    ),
                    border: isCustomSelected
                        ? Border.all(color: palette.brandPrimary, width: 2.w)
                        : null,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCustomSelected
                          ? Color(selectedColorValue)
                          : palette.bgPrimary,
                    ),
                    child: Center(
                      child: Icon(
                        IconsaxPlusLinear.colorfilter,
                        size: 18.r,
                        color: isCustomSelected
                            ? (Color(selectedColorValue).computeLuminance() > 0.5
                                ? AppColors.plateCharacters
                                : AppColors.onBrandPrimary)
                            : palette.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
