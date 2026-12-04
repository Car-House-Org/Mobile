import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

Future<int?> showExtendArrivalSheet(BuildContext context) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) => const _ExtendArrivalSheetContent(),
  );
}

class _ExtendArrivalSheetContent extends StatefulWidget {
  const _ExtendArrivalSheetContent();

  @override
  State<_ExtendArrivalSheetContent> createState() =>
      _ExtendArrivalSheetContentState();
}

class _ExtendArrivalSheetContentState
    extends State<_ExtendArrivalSheetContent> {
  static const List<int> _durations = [15, 30, 45];
  int _selectedMinutes = 15;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    IconsaxPlusBold.timer_1,
                    size: 22.r,
                    color: palette.brandPrimary,
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Text(
                      'Extend Arrival Window',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                'Choose how much extra time you need before gate entry.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.largeGap),
              Row(
                children: List.generate(_durations.length, (index) {
                  final minutes = _durations[index];
                  final isSelected = _selectedMinutes == minutes;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _durations.length - 1 ? 10.w : 0,
                      ),
                      child: Material(
                        color: isSelected
                            ? palette.brandPrimary.withValues(alpha: 0.12)
                            : palette.bgPrimary,
                        borderRadius: BorderRadius.circular(14.r),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedMinutes = minutes;
                            });
                          },
                          borderRadius: BorderRadius.circular(14.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: isSelected
                                    ? palette.brandPrimary
                                    : palette.borderSubtle,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '+$minutes',
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: isSelected
                                        ? palette.brandPrimary
                                        : palette.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  'min',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: isSelected
                                        ? palette.brandPrimary
                                        : palette.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: AppSpacing.largeGap),
              CustomPrimaryButton(
                text: 'Confirm Extension',
                onPressed: () => Navigator.of(context).pop(_selectedMinutes),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
