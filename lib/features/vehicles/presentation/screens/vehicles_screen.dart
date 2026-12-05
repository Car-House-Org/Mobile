import 'package:car_house_app/core/routing/app_router.dart';
import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/confirmation_bottom_sheet.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/guest_auth_prompt.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_cubit.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_state.dart';
import 'package:car_house_app/features/vehicles/presentation/screens/add_vehicle_screen.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/swipe_tutorial_dialog.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/swipeable_vehicle_card.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/tinted_car_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class VehiclesScreen extends StatelessWidget {
  const VehiclesScreen({super.key});

  static bool _hasShownTutorialDialog = false;

  static void resetTutorialForTesting() {
    _hasShownTutorialDialog = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vehicles')),
      body: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, sessionState) {
          if (sessionState is! SessionAuthenticated) {
            return const GuestAuthPrompt(
              icon: IconsaxPlusLinear.car,
              title: 'Manage Your Vehicles',
              subtitle:
                  'Sign in to save your license plates for fast Smart Gate entry.',
            );
          }

          return BlocProvider<VehiclesCubit>(
            key: ValueKey<String>(sessionState.user.id),
            create: (_) => VehiclesCubit(userId: sessionState.user.id),
            child: const _AuthenticatedVehiclesBody(),
          );
        },
      ),
    );
  }
}

class _AuthenticatedVehiclesBody extends StatefulWidget {
  const _AuthenticatedVehiclesBody();

  @override
  State<_AuthenticatedVehiclesBody> createState() =>
      _AuthenticatedVehiclesBodyState();
}

class _AuthenticatedVehiclesBodyState extends State<_AuthenticatedVehiclesBody> {
  bool _tutorialScheduled = false;

  void _maybeScheduleTutorial(BuildContext context, List<VehicleModel> vehicles) {
    final shellIndex = MainShellTabScope.maybeCurrentIndexOf(context) ??
        StatefulNavigationShell.maybeOf(context)?.currentIndex;
    final isVehiclesTabActive = shellIndex == null ? true : shellIndex == 2;

    if (!isVehiclesTabActive ||
        vehicles.isEmpty ||
        VehiclesScreen._hasShownTutorialDialog ||
        _tutorialScheduled) {
      return;
    }

    _tutorialScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tutorialScheduled = false;
      if (!mounted) {
        return;
      }
      final currentShellIndex = MainShellTabScope.maybeCurrentIndexOf(context) ??
          StatefulNavigationShell.maybeOf(context)?.currentIndex;
      final isStillActive =
          currentShellIndex == null ? true : currentShellIndex == 2;
      if (!isStillActive || VehiclesScreen._hasShownTutorialDialog) {
        return;
      }
      final currentVehicles = context.read<VehiclesCubit>().state.vehicles;
      if (currentVehicles.isEmpty) {
        return;
      }
      VehiclesScreen._hasShownTutorialDialog = true;
      showSwipeTutorialDialog(context);
    });
  }

  Future<void> _openAddEditVehicle(
    BuildContext context, {
    VehicleModel? vehicleToEdit,
  }) async {
    final changed = await context.push<bool>(
      Routes.addVehicle,
      extra: AddVehicleArgs(
        isOnboardingFlow: false,
        vehicleToEdit: vehicleToEdit,
      ),
    );
    if (changed == true && context.mounted) {
      context.read<VehiclesCubit>().loadVehicles();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    VehicleModel vehicle,
  ) async {
    final confirmed = await showConfirmationBottomSheet(
      context: context,
      title: 'Delete Vehicle',
      subtitle:
          'Are you sure you want to remove ${vehicle.model} (${vehicle.formattedPlate})?',
      confirmLabel: 'Delete',
      icon: IconsaxPlusLinear.trash,
    );
    if (confirmed && context.mounted) {
      await context.read<VehiclesCubit>().deleteVehicle(vehicle.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    MainShellTabScope.maybeCurrentIndexOf(context);

    return BlocBuilder<VehiclesCubit, VehiclesState>(
      builder: (context, state) {
        final vehicles = state.vehicles;
        _maybeScheduleTutorial(context, vehicles);

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontalPadding,
            AppSpacing.standardGap,
            AppSpacing.screenHorizontalPadding,
            120.h,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Saved Vehicles (${vehicles.length})',
                  style: textTheme.titleMedium,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.standardGap),
            if (vehicles.isEmpty)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontalPadding,
                  vertical: AppSpacing.extraLargeGap,
                ),
                decoration: BoxDecoration(
                  color: palette.bgSurface,
                  borderRadius: AppSpacing.cardBorderRadius,
                  border: Border.all(color: palette.borderSubtle, width: 1),
                ),
                child: Column(
                  children: [
                    Icon(
                      IconsaxPlusLinear.car,
                      size: 44.r,
                      color: palette.brandPrimary,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'No vehicles added yet',
                      style: textTheme.titleMedium,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Add your vehicle to speed up Smart Gate entry.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(vehicles.length, (index) {
                final vehicle = vehicles[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: SwipeableVehicleCard(
                    vehicleKey: vehicle.id,
                    onEdit: () => _openAddEditVehicle(
                      context,
                      vehicleToEdit: vehicle,
                    ),
                    onDelete: () => _confirmDelete(context, vehicle),
                    child: _VehicleItemCard(vehicle: vehicle),
                  ),
                );
              }),
            SizedBox(height: AppSpacing.smallGap),
            CustomPrimaryButton(
              text: '+ Add New Vehicle',
              onPressed: () => _openAddEditVehicle(context),
            ),
          ],
        );
      },
    );
  }
}

class _VehicleItemCard extends StatelessWidget {
  const _VehicleItemCard({required this.vehicle});

  final VehicleModel vehicle;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(
          color: vehicle.isDefault ? palette.brandPrimary : palette.borderSubtle,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          TintedCarPreview(
            colorValue: vehicle.colorValue,
            width: 66.w,
            height: 44.h,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        vehicle.model,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    if (vehicle.isDefault) ...[
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.brandPrimary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          'Default',
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.brandPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.bgPrimary,
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: palette.borderSubtle,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          vehicle.formattedPlate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        vehicle.colorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
