import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GarageFilterChips extends StatelessWidget {
  const GarageFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
    this.elevated = false,
  });

  final GarageFilter selectedFilter;
  final ValueChanged<GarageFilter> onFilterSelected;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: elevated ? Clip.none : Clip.hardEdge,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontalPadding,
        ),
        itemCount: GarageFilter.values.length,
        separatorBuilder: (context, index) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final filter = GarageFilter.values[index];
          final isSelected = filter == selectedFilter;

          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100.r),
              boxShadow: elevated
                  ? [
                      BoxShadow(
                        color: AppColors.shadow.withValues(
                          alpha: isDark ? 0.35 : 0.10,
                        ),
                        blurRadius: 10.r,
                        offset: Offset(0, 3.h),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: isSelected ? palette.brandPrimary : palette.bgSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100.r),
                side: BorderSide(
                  color: isSelected
                      ? palette.brandPrimary
                      : palette.borderSubtle,
                  width: 1,
                ),
              ),
              child: InkWell(
                onTap: () => onFilterSelected(filter),
                borderRadius: BorderRadius.circular(100.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Center(
                    child: Text(
                      filter.label,
                      style: textTheme.labelSmall?.copyWith(
                        color: isSelected
                            ? AppColors.onBrandPrimary
                            : palette.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
