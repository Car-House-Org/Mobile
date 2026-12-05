import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/tinted_car_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Future<int?> showCustomColorPickerSheet(
  BuildContext context, {
  required int initialColorValue,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) => _CustomColorPickerSheet(
      initialColorValue: initialColorValue,
    ),
  );
}

class _CustomColorPickerSheet extends StatefulWidget {
  const _CustomColorPickerSheet({required this.initialColorValue});

  final int initialColorValue;

  @override
  State<_CustomColorPickerSheet> createState() =>
      _CustomColorPickerSheetState();
}

class _CustomColorPickerSheetState extends State<_CustomColorPickerSheet> {
  late HSLColor _hslColor;

  @override
  void initState() {
    super.initState();
    _hslColor = HSLColor.fromColor(Color(widget.initialColorValue));
  }

  String _formatHex(int argbValue) {
    return '#${(argbValue & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final selectedColor = _hslColor.toColor();
    final selectedValue = selectedColor.toARGB32();
    final hexLabel = _formatHex(selectedValue);

    return Container(
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border(
          top: BorderSide(color: palette.borderSubtle, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontalPadding,
            12.h,
            AppSpacing.screenHorizontalPadding,
            AppSpacing.largeGap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: palette.borderSubtle,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.standardGap),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Custom Vehicle Color',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.bgPrimary,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: palette.borderSubtle, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selectedColor,
                            border: Border.all(
                              color: palette.borderSubtle,
                              width: 1,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          hexLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.standardGap),
              Container(
                height: 112.h,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: palette.bgPrimary,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: palette.borderSubtle, width: 1),
                ),
                child: Center(
                  child: TintedCarPreview(
                    colorValue: selectedValue,
                    height: 84.h,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.standardGap),
              _HslGradientSlider(
                label: 'Hue',
                valueText: '${_hslColor.hue.round()}°',
                value: _hslColor.hue,
                max: 360.0,
                gradientColors: AppColors.hueSpectrumColors,
                thumbColor: HSLColor.fromAHSL(1, _hslColor.hue, 1, 0.5).toColor(),
                onChanged: (hue) {
                  setState(() {
                    _hslColor = _hslColor.withHue(hue);
                  });
                },
              ),
              SizedBox(height: 12.h),
              _HslGradientSlider(
                label: 'Saturation',
                valueText: '${(_hslColor.saturation * 100).round()}%',
                value: _hslColor.saturation,
                max: 1.0,
                gradientColors: [
                  _hslColor.withSaturation(0).toColor(),
                  _hslColor.withSaturation(1).toColor(),
                ],
                thumbColor: selectedColor,
                onChanged: (saturation) {
                  setState(() {
                    _hslColor = _hslColor.withSaturation(saturation);
                  });
                },
              ),
              SizedBox(height: 12.h),
              _HslGradientSlider(
                label: 'Lightness',
                valueText: '${(_hslColor.lightness * 100).round()}%',
                value: _hslColor.lightness,
                max: 1.0,
                gradientColors: [
                  _hslColor.withLightness(0.1).toColor(),
                  _hslColor.withLightness(0.5).toColor(),
                  _hslColor.withLightness(0.95).toColor(),
                ],
                thumbColor: selectedColor,
                onChanged: (lightness) {
                  setState(() {
                    _hslColor = _hslColor.withLightness(lightness);
                  });
                },
              ),
              SizedBox(height: AppSpacing.largeGap),
              CustomPrimaryButton(
                text: 'Apply Color',
                onPressed: () => Navigator.of(context).pop(selectedValue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HslGradientSlider extends StatelessWidget {
  const _HslGradientSlider({
    required this.label,
    required this.valueText,
    required this.value,
    required this.max,
    required this.gradientColors,
    required this.thumbColor,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double max;
  final List<Color> gradientColors;
  final Color thumbColor;
  final ValueChanged<double> onChanged;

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
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: palette.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              valueText,
              style: textTheme.labelMedium?.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        SizedBox(
          height: 28.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 12.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.r),
                  gradient: LinearGradient(colors: gradientColors),
                  border: Border.all(color: palette.borderSubtle, width: 1),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12.h,
                  activeTrackColor: AppColors.transparent,
                  inactiveTrackColor: AppColors.transparent,
                  thumbColor: thumbColor,
                  overlayColor: palette.brandPrimary.withValues(alpha: 0.16),
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: 9.r,
                    elevation: 2,
                  ),
                ),
                child: Slider(
                  value: value.clamp(0.0, max),
                  min: 0.0,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
