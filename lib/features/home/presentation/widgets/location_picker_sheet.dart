import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/home/logic/garage_search_matcher.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

Future<void> showLocationPickerSheet(BuildContext context) {
  final homeCubit = context.read<HomeCubit>();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) {
      return BlocProvider.value(
        value: homeCubit,
        child: const LocationPickerSheet(),
      );
    },
  );
}

class LocationPickerSheet extends StatefulWidget {
  const LocationPickerSheet({super.key});

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final trimmedQuery = _query.trim();

    final List<SupportedArea> areas;
    if (trimmedQuery.isEmpty) {
      areas = MockGarageRepository.supportedAreas.toList();
    } else {
      final scoredAreas = <({SupportedArea area, int score})>[];
      for (final area in MockGarageRepository.supportedAreas) {
        final score = GarageSearchMatcher.scoreTextMatch(area.name, trimmedQuery);
        if (score > 0) {
          scoredAreas.add((area: area, score: score));
        }
      }
      scoredAreas.sort((a, b) => b.score.compareTo(a.score));
      areas = scoredAreas.map((entry) => entry.area).toList();
    }

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: palette.borderSubtle, width: 1),
    );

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
            AppSpacing.largeGap + bottomInset,
          ),
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              return Column(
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
                  Text(
                    'Select Location',
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge,
                  ),
                  SizedBox(height: AppSpacing.standardGap),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textPrimary,
                    ),
                    cursorColor: palette.brandPrimary,
                    decoration: InputDecoration(
                      hintText: 'Search area or city...',
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                      filled: true,
                      fillColor: palette.bgPrimary,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      prefixIcon: Icon(
                        IconsaxPlusLinear.search_normal,
                        size: 18.r,
                        color: palette.textSecondary,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: Icon(
                                IconsaxPlusLinear.close_circle,
                                size: 18.r,
                                color: palette.textSecondary,
                              ),
                            )
                          : null,
                      border: inputBorder,
                      enabledBorder: inputBorder,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: palette.brandPrimary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Material(
                    color: palette.brandPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12.r),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        context
                            .read<HomeCubit>()
                            .detectCurrentLocation(silent: false);
                      },
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 13.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: palette.brandPrimary.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              IconsaxPlusBold.gps,
                              size: 20.r,
                              color: palette.brandPrimary,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                'Use Current Location',
                                style: textTheme.titleSmall?.copyWith(
                                  color: palette.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              IconsaxPlusLinear.arrow_right_3,
                              size: 16.r,
                              color: palette.brandPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    'Supported Areas',
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 240.h),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: areas.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 8.h),
                      itemBuilder: (context, index) {
                        final area = areas[index];
                        final isSelected = state.selectedArea == area.name;
                        final count = state.garageCountForArea(area.name);

                        return Material(
                          color: palette.bgPrimary,
                          borderRadius: BorderRadius.circular(12.r),
                          child: InkWell(
                            onTap: () {
                              context.read<HomeCubit>().selectArea(area.name);
                              Navigator.of(context).pop();
                            },
                            borderRadius: BorderRadius.circular(12.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: isSelected
                                      ? palette.brandPrimary
                                      : palette.borderSubtle,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    area.isAllAreas
                                        ? IconsaxPlusLinear.global
                                        : IconsaxPlusLinear.location,
                                    size: 18.r,
                                    color: isSelected
                                        ? palette.brandPrimary
                                        : palette.textSecondary,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          area.name,
                                          style: textTheme.titleSmall?.copyWith(
                                            color: palette.textPrimary,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          '$count ${count == 1 ? 'garage' : 'garages'}',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      IconsaxPlusBold.tick_circle,
                                      size: 20.r,
                                      color: palette.brandPrimary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
