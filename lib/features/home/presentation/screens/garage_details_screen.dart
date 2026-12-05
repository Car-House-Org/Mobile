import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_image.dart';
import 'package:car_house_app/features/home/presentation/widgets/review_card.dart';
import 'package:car_house_app/features/home/presentation/widgets/static_map_preview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class GarageDetailsScreen extends StatelessWidget {
  const GarageDetailsScreen({
    super.key,
    required this.garageId,
  });

  final String garageId;

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  void _onOpenInMap(BuildContext context, GarageModel garage) {
    context.read<HomeCubit>().openGarageOnMap(garage);
    _onBack(context);
  }

  void _onBookNow(BuildContext context, GarageModel garage) {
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

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final garage = context.watch<HomeCubit>().state.garageById(garageId) ??
        MockGarageRepository.instance.getGarageById(garageId);

    if (garage == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => _onBack(context),
            icon: Icon(
              IconsaxPlusLinear.arrow_left,
              size: 22.r,
              color: palette.textPrimary,
            ),
          ),
          title: const Text('Garage Details'),
        ),
        body: Center(
          child: Text('Garage not found', style: textTheme.titleMedium),
        ),
      );
    }

    final isFull = garage.isFull;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => _onBack(context),
          icon: Icon(
            IconsaxPlusLinear.arrow_left,
            size: 22.r,
            color: palette.textPrimary,
          ),
        ),
        title: const Text('Garage Details'),
        actions: [
          BlocSelector<HomeCubit, HomeState, bool>(
            selector: (state) => state.isFavorite(garage.id),
            builder: (context, isFavorite) {
              return Padding(
                padding: EdgeInsets.only(right: AppSpacing.horizontalSmallGap),
                child: IconButton(
                  onPressed: () {
                    if (!context.read<SessionCubit>().isAuthenticated) {
                      AppSnackBar.showInfo(
                        context,
                        'Please sign in to save garages to your favorites',
                      );
                      return;
                    }
                    context.read<HomeCubit>().toggleFavorite(garage.id);
                  },
                  icon: Icon(
                    isFavorite
                        ? IconsaxPlusBold.heart
                        : IconsaxPlusLinear.heart,
                    size: 22.r,
                    color: isFavorite
                        ? palette.accentDanger
                        : palette.textPrimary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontalPadding,
          vertical: 12.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GarageImage(
              imagePath: garage.imagePath,
              isNetworkImage: garage.isNetworkImage,
              height: 200.h,
              borderRadius: BorderRadius.circular(16.r),
            ),
            SizedBox(height: AppSpacing.standardGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    garage.name,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 18.r,
                        color: AppColors.starRating,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        garage.rating.toStringAsFixed(1),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text.rich(
              TextSpan(
                text: '${garage.distanceKm} km away  •  ',
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
                children: [
                  TextSpan(
                    text: isFull
                        ? 'Full • 0 spots left'
                        : 'Available • ${garage.availableSpots} spots left',
                    style: textTheme.labelMedium?.copyWith(
                      color: isFull
                          ? palette.accentDanger
                          : palette.accentAvailable,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.largeGap),
            StaticMapPreviewCard(
              coordinates: garage.coordinates,
              onOpenMapTap: () => _onOpenInMap(context, garage),
            ),
            SizedBox(height: AppSpacing.largeGap),
            Text('Facilities', style: textTheme.titleMedium),
            SizedBox(height: 12.h),
            _FacilitiesRow(facilities: garage.facilities),
            SizedBox(height: AppSpacing.largeGap),
            Text(
              'Reviews (${garage.reviews.length})',
              style: textTheme.titleMedium,
            ),
            SizedBox(height: 12.h),
            ...garage.reviews.map(
              (review) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: ReviewCard(review: review),
              ),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ),
      bottomNavigationBar: _GarageDetailsBottomBar(
        garage: garage,
        onBookNow: () => _onBookNow(context, garage),
      ),
    );
  }
}

class _FacilitiesRow extends StatelessWidget {
  const _FacilitiesRow({required this.facilities});

  final List<String> facilities;

  IconData _iconForFacility(String facility) {
    final lower = facility.toLowerCase();
    if (lower.contains('cctv')) {
      return IconsaxPlusLinear.video;
    }
    if (lower.contains('gate')) {
      return IconsaxPlusLinear.scan;
    }
    return IconsaxPlusLinear.shield_tick;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: List.generate(facilities.length, (index) {
        final label = facilities[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < facilities.length - 1 ? 10.w : 0,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
              decoration: BoxDecoration(
                color: palette.bgSurface,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: palette.borderSubtle, width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _iconForFacility(label),
                    size: 22.r,
                    color: palette.brandPrimary,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _GarageDetailsBottomBar extends StatelessWidget {
  const _GarageDetailsBottomBar({
    required this.garage,
    required this.onBookNow,
  });

  final GarageModel garage;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bgSurface,
        border: Border(
          top: BorderSide(color: palette.borderSubtle, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontalPadding,
            vertical: 14.h,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${garage.pricePerHour} EGP/hr',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                flex: 5,
                child: garage.isFull
                    ? Container(
                        height: 52.h,
                        decoration: BoxDecoration(
                          color: palette.borderSubtle,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Garage Full',
                          style: textTheme.labelLarge?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      )
                    : CustomPrimaryButton(
                        text: 'Book Now',
                        onPressed: onBookNow,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
