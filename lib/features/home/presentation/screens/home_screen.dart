import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_card.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_filter_chips.dart';
import 'package:car_house_app/features/home/presentation/widgets/home_map_view.dart';
import 'package:car_house_app/features/home/presentation/widgets/location_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
    final cubit = context.read<HomeCubit>();
    _searchController.text = cubit.state.searchQuery;
    cubit.ensureInitialHomeLoad();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onBookGarage(GarageModel garage) {
    if (garage.isFull) {
      return;
    }
    final isAuthenticated = context.read<SessionCubit>().isAuthenticated;
    if (!isAuthenticated) {
      AppSnackBar.showInfo(context, 'Please sign in to book a parking spot');
      context.push(Routes.signIn);
      return;
    }
    if (context.read<BookingCubit>().state.hasActiveBooking) {
      AppSnackBar.showWarning(
        context,
        'You already have an active booking. Complete or cancel it first.',
      );
      return;
    }
    context.push(Routes.selectFloorPath(garage.id));
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<HomeCubit>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (previous, current) =>
          previous.locationMessageId != current.locationMessageId ||
          previous.searchQuery != current.searchQuery,
      listener: (context, state) {
        if (_searchController.text != state.searchQuery) {
          _searchController.text = state.searchQuery;
        }
        if (state.locationMessage != null && state.locationMessageId > 0) {
          AppSnackBar.showInfo(context, state.locationMessage!);
        }
      },
      child: Scaffold(
        body: BlocSelector<HomeCubit, HomeState, bool>(
          selector: (state) => state.isMapView,
          builder: (context, isMapView) {
            if (isMapView) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: HomeMapView(
                      onOpenDetails: (garage) => context.push(
                        Routes.garageDetailsPath(garage.id),
                      ),
                      onBookGarage: _onBookGarage,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 195.h + MediaQuery.of(context).padding.top,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.45, 0.80, 1.0],
                            colors: [
                              scaffoldBg.withValues(alpha: 0.95),
                              scaffoldBg.withValues(alpha: 0.65),
                              scaffoldBg.withValues(alpha: 0.20),
                              scaffoldBg.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HomeTopControls(
                            searchController: _searchController,
                            onClearSearch: _clearSearch,
                            isFloating: true,
                          ),
                          BlocSelector<HomeCubit, HomeState, bool>(
                            selector: (state) => state.filteredGarages.isEmpty,
                            builder: (context, isEmpty) {
                              if (!isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: EdgeInsets.fromLTRB(
                                  AppSpacing.screenHorizontalPadding,
                                  10.h,
                                  AppSpacing.screenHorizontalPadding,
                                  0,
                                ),
                                child: _MapEmptySearchBanner(
                                  onClear: _clearSearch,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeTopControls(
                    searchController: _searchController,
                    onClearSearch: _clearSearch,
                    isFloating: false,
                  ),
                  SizedBox(height: 12.h),
                  Expanded(
                    child: BlocBuilder<HomeCubit, HomeState>(
                      builder: (context, state) {
                        final palette = AppColors.of(context);
                        final Widget content;
                        if (state.isLoading) {
                          content = const _GaragesSkeletonList();
                        } else if (state.filteredGarages.isEmpty) {
                          content = _EmptyGaragesState(onReset: _clearSearch);
                        } else {
                          content = ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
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
                        }

                        return RefreshIndicator(
                          color: palette.brandPrimary,
                          backgroundColor: palette.bgSurface,
                          onRefresh: () =>
                              context.read<HomeCubit>().loadGarages(),
                          child: content,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeTopControls extends StatelessWidget {
  const _HomeTopControls({
    required this.searchController,
    required this.onClearSearch,
    required this.isFloating,
  });

  final TextEditingController searchController;
  final VoidCallback onClearSearch;
  final bool isFloating;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontalPadding,
            12.h,
            AppSpacing.screenHorizontalPadding,
            12.h,
          ),
          child: BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (previous, current) =>
                previous.headerLocationLabel != current.headerLocationLabel ||
                previous.isLocating != current.isLocating ||
                previous.isMapView != current.isMapView,
            builder: (context, state) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: InkWell(
                      onTap: () => showLocationPickerSheet(context),
                      borderRadius: BorderRadius.circular(8.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 4.h,
                          horizontal: 2.w,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              IconsaxPlusLinear.location,
                              size: 20.r,
                              color: palette.brandPrimary,
                            ),
                            SizedBox(width: 8.w),
                            Flexible(
                              child: Text(
                                state.headerLocationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            if (state.isLocating)
                              SizedBox(
                                width: 14.r,
                                height: 14.r,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.8,
                                  color: palette.brandPrimary,
                                ),
                              )
                            else
                              Icon(
                                IconsaxPlusLinear.arrow_down_1,
                                size: 16.r,
                                color: palette.textSecondary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: palette.bgSurface,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: palette.borderSubtle,
                        width: 1,
                      ),
                      boxShadow: isFloating
                          ? [
                              BoxShadow(
                                color: AppColors.shadow.withValues(
                                  alpha: isDark ? 0.38 : 0.12,
                                ),
                                blurRadius: 12.r,
                                offset: Offset(0, 4.h),
                              ),
                            ]
                          : null,
                    ),
                    child: Material(
                      color: AppColors.transparent,
                      borderRadius: BorderRadius.circular(12.r),
                      child: InkWell(
                        onTap: () => context.read<HomeCubit>().toggleMapView(),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Center(
                          child: Icon(
                            state.isMapView
                                ? IconsaxPlusBold.element_3
                                : IconsaxPlusBold.map_1,
                            size: state.isMapView ? 21.sp : 22.sp,
                            color: palette.brandPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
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

              final textField = TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) =>
                    context.read<HomeCubit>().updateSearchQuery(value),
                onSubmitted: (_) {
                  FocusScope.of(context).unfocus();
                  context.read<HomeCubit>().submitSearchOnMap();
                },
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
                          onPressed: onClearSearch,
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

              if (!isFloating) {
                return textField;
              }

              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(
                        alpha: isDark ? 0.38 : 0.10,
                      ),
                      blurRadius: 14.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: textField,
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
              elevated: isFloating,
            );
          },
        ),
      ],
    );
  }
}

class _GaragesSkeletonList extends StatelessWidget {
  const _GaragesSkeletonList();

  static const List<GarageModel> _dummyGarages = [
    GarageModel(
      id: 'skel_1',
      name: 'El Shorouk Smart Parking',
      city: 'El Shorouk City',
      area: 'El Shorouk City',
      latitude: 30.12,
      longitude: 31.60,
      distanceKm: 1.5,
      availableSpots: 14,
      totalSpots: 60,
      pricePerHour: 25,
      rating: 4.8,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: ['Covered'],
      reviews: [],
      floors: [
        FloorModel(
          id: 'sf_1',
          name: 'Floor 1',
          availableSpots: 14,
          totalSpots: 60,
        ),
      ],
    ),
    GarageModel(
      id: 'skel_2',
      name: 'Sky Plaza Underground Garage',
      city: 'El Shorouk City',
      area: 'El Shorouk City',
      latitude: 30.11,
      longitude: 31.61,
      distanceKm: 2.1,
      availableSpots: 8,
      totalSpots: 45,
      pricePerHour: 20,
      rating: 4.6,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: ['Covered'],
      reviews: [],
      floors: [
        FloorModel(
          id: 'sf_2',
          name: 'Floor 1',
          availableSpots: 8,
          totalSpots: 45,
        ),
      ],
    ),
    GarageModel(
      id: 'skel_3',
      name: 'Panorama Mall Covered Parking',
      city: 'El Shorouk City',
      area: 'El Shorouk City',
      latitude: 30.13,
      longitude: 31.61,
      distanceKm: 2.7,
      availableSpots: 12,
      totalSpots: 80,
      pricePerHour: 30,
      rating: 4.9,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: ['Covered'],
      reviews: [],
      floors: [
        FloorModel(
          id: 'sf_3',
          name: 'Floor 1',
          availableSpots: 12,
          totalSpots: 80,
        ),
      ],
    ),
    GarageModel(
      id: 'skel_4',
      name: 'Citystars Multi-Floor Garage',
      city: 'Nasr City',
      area: 'Nasr City',
      latitude: 30.07,
      longitude: 31.34,
      distanceKm: 3.5,
      availableSpots: 19,
      totalSpots: 50,
      pricePerHour: 15,
      rating: 4.4,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: ['Covered'],
      reviews: [],
      floors: [
        FloorModel(
          id: 'sf_4',
          name: 'Floor 1',
          availableSpots: 19,
          totalSpots: 50,
        ),
      ],
    ),
    GarageModel(
      id: 'skel_5',
      name: 'Cairo Festival Smart Parking',
      city: 'New Cairo',
      area: 'New Cairo',
      latitude: 30.02,
      longitude: 31.40,
      distanceKm: 2.6,
      availableSpots: 31,
      totalSpots: 150,
      pricePerHour: 35,
      rating: 4.9,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: ['Covered'],
      reviews: [],
      floors: [
        FloorModel(
          id: 'sf_5',
          name: 'Floor 1',
          availableSpots: 31,
          totalSpots: 150,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: isDark
            ? AppColors.darkSkeletonBase
            : AppColors.lightSkeletonBase,
        highlightColor: isDark
            ? AppColors.darkSkeletonHighlight
            : AppColors.lightSkeletonHighlight,
      ),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontalPadding,
          4.h,
          AppSpacing.screenHorizontalPadding,
          110.h,
        ),
        itemCount: _dummyGarages.length,
        separatorBuilder: (context, index) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          return GarageCard(
            garage: _dummyGarages[index],
            onCardTap: () {},
            onBookTap: () {},
          );
        },
      ),
    );
  }
}

class _MapEmptySearchBanner extends StatelessWidget {
  const _MapEmptySearchBanner({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: isDark ? 0.38 : 0.12),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            IconsaxPlusLinear.search_normal,
            size: 18.r,
            color: palette.textSecondary,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'No garages match your search',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Clear',
              style: textTheme.labelSmall?.copyWith(
                color: palette.brandPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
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

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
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
            ),
          ),
        );
      },
    );
  }
}
