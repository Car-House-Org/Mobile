import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_card.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_filter_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<HomeCubit>().state.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onMapButtonTap() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Map view coming soon')),
      );
  }

  void _onBookGarage(GarageModel garage) {
    if (garage.isFull) {
      return;
    }
    final isAuthenticated = context.read<SessionCubit>().isAuthenticated;
    if (!isAuthenticated) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please sign in to book a parking spot'),
          ),
        );
      context.push(Routes.signIn);
      return;
    }
    context.push(Routes.garageDetailsPath(garage.id));
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<HomeCubit>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                12.h,
                AppSpacing.screenHorizontalPadding,
                12.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        IconsaxPlusLinear.location,
                        size: 20.r,
                        color: palette.brandPrimary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'El Shorouk City',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: _onMapButtonTap,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      IconsaxPlusBold.map_1,
                      size: 22.r,
                      color: palette.brandPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontalPadding,
              ),
              child: BlocSelector<HomeCubit, HomeState, String>(
                selector: (state) => state.searchQuery,
                builder: (context, searchQuery) {
                  final radius = BorderRadius.circular(14.r);
                  final border = OutlineInputBorder(
                    borderRadius: radius,
                    borderSide: BorderSide(
                      color: palette.borderSubtle,
                      width: 1,
                    ),
                  );

                  return TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        context.read<HomeCubit>().updateSearchQuery(value),
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textPrimary,
                    ),
                    cursorColor: palette.brandPrimary,
                    decoration: InputDecoration(
                      hintText: 'Search garages...',
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                      filled: true,
                      fillColor: palette.bgSurface,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 13.h,
                      ),
                      prefixIcon: Icon(
                        IconsaxPlusLinear.search_normal,
                        size: 19.r,
                        color: palette.textSecondary,
                      ),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: _clearSearch,
                              icon: Icon(
                                IconsaxPlusLinear.close_circle,
                                size: 19.r,
                                color: palette.textSecondary,
                              ),
                            )
                          : null,
                      border: border,
                      enabledBorder: border,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: radius,
                        borderSide: BorderSide(
                          color: palette.brandPrimary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 12.h),
            BlocSelector<HomeCubit, HomeState, GarageFilter>(
              selector: (state) => state.selectedFilter,
              builder: (context, selectedFilter) {
                return GarageFilterChips(
                  selectedFilter: selectedFilter,
                  onFilterSelected: (filter) =>
                      context.read<HomeCubit>().selectFilter(filter),
                );
              },
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  if (state.filteredGarages.isEmpty) {
                    return _EmptyGaragesState(onReset: _clearSearch);
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontalPadding,
                      4.h,
                      AppSpacing.screenHorizontalPadding,
                      110.h,
                    ),
                    itemCount: state.filteredGarages.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final garage = state.filteredGarages[index];
                      return GarageCard(
                        garage: garage,
                        onCardTap: () => context.push(
                          Routes.garageDetailsPath(garage.id),
                        ),
                        onBookTap: () => _onBookGarage(garage),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyGaragesState extends StatelessWidget {
  const _EmptyGaragesState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontalPadding,
        AppSpacing.largeGap,
        AppSpacing.screenHorizontalPadding,
        110.h,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              IconsaxPlusLinear.search_normal,
              size: 44.r,
              color: palette.textSecondary,
            ),
            SizedBox(height: 12.h),
            Text('No garages found', style: textTheme.titleMedium),
            SizedBox(height: 6.h),
            Text(
              'Try searching with a different keyword or filter.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: onReset,
              child: Text(
                'Clear Search',
                style: textTheme.labelMedium?.copyWith(
                  color: palette.brandPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
