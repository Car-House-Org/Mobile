import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/features/bookings/logic/booking_cubit.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:car_house_app/features/home/presentation/widgets/garage_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class FavoriteGaragesScreen extends StatelessWidget {
  const FavoriteGaragesScreen({super.key});

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.profile);
    }
  }

  void _onBookGarage(BuildContext context, GarageModel garage) {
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
        title: const Text('Favorite Garages'),
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final favorites = state.allGarages
              .where((g) => state.favoriteGarageIds.contains(g.id))
              .toList();

          if (favorites.isEmpty) {
            return Padding(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76.w,
                      height: 76.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.bgSurface,
                        border: Border.all(
                          color: palette.borderSubtle,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          IconsaxPlusLinear.heart,
                          size: 32.r,
                          color: palette.brandPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.standardGap),
                    Text(
                      'No Favorite Garages Yet',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall,
                    ),
                    SizedBox(height: AppSpacing.smallGap),
                    Text(
                      'Tap the heart icon on any garage to save it here for quick access.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontalPadding,
              vertical: AppSpacing.standardGap,
            ),
            itemCount: favorites.length,
            separatorBuilder: (context, index) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final garage = favorites[index];
              return _FavoriteGarageCard(
                garage: garage,
                onTap: () => context.push(Routes.garageDetailsPath(garage.id)),
                onToggleFavorite: () =>
                    context.read<HomeCubit>().toggleFavorite(garage.id),
                onBookTap: () => _onBookGarage(context, garage),
              );
            },
          );
        },
      ),
    );
  }
}

class _FavoriteGarageCard extends StatelessWidget {
  const _FavoriteGarageCard({
    required this.garage,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onBookTap,
  });

  final GarageModel garage;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onBookTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isFull = garage.isFull;

    return Material(
      color: palette.bgSurface,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          child: Row(
            children: [
              GarageImage(
                imagePath: garage.imagePath,
                isNetworkImage: garage.isNetworkImage,
                width: 88.w,
                height: 88.w,
                borderRadius: BorderRadius.circular(12.r),
                dimmed: isFull,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 88.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              garage.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: onToggleFavorite,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                              child: Icon(
                                IconsaxPlusBold.heart,
                                size: 20.r,
                                color: palette.accentDanger,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16.r,
                            color: AppColors.starRating,
                          ),
                          SizedBox(width: 4.w),
                          Flexible(
                            child: Text.rich(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: garage.rating.toStringAsFixed(1),
                                    style: textTheme.labelMedium?.copyWith(
                                      color: palette.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' • ${garage.distanceKm.toStringAsFixed(1)} km • ',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: isFull
                                        ? 'Full'
                                        : '${garage.availableSpots} spots left',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: isFull
                                          ? palette.accentDanger
                                          : palette.accentAvailable,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              '${garage.pricePerHour} EGP/hr',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                color: palette.brandPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          if (isFull)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 7.h,
                              ),
                              decoration: BoxDecoration(
                                color: palette.borderSubtle,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'Full',
                                style: textTheme.labelMedium?.copyWith(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          else
                            Material(
                              color: palette.brandPrimary,
                              borderRadius: BorderRadius.circular(10.r),
                              child: InkWell(
                                onTap: onBookTap,
                                borderRadius: BorderRadius.circular(10.r),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 7.h,
                                  ),
                                  child: Text(
                                    'Book',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: AppColors.onBrandPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
