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
  });

  final GarageFilter selectedFilter;
  final ValueChanged<GarageFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontalPadding,
        ),
        itemCount: GarageFilter.values.length,
        separatorBuilder: (context, index) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final filter = GarageFilter.values[index];
          final isSelected = filter == selectedFilter;

          return Material(
            color: isSelected ? palette.brandPrimary : palette.bgSurface,
            borderRadius: BorderRadius.circular(100.r),
            child: InkWell(
              onTap: () => onFilterSelected(filter),
              borderRadius: BorderRadius.circular(100.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(
                    color: isSelected
                        ? palette.brandPrimary
                        : palette.borderSubtle,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  filter.label,
                  style: textTheme.labelSmall?.copyWith(
                    color: isSelected
                        ? AppColors.onBrandPrimary
                        : palette.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
