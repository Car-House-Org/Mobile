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
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class VehiclesScreen extends StatelessWidget {
  const VehiclesScreen({super.key});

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

class _AuthenticatedVehiclesBody extends StatelessWidget {
  const _AuthenticatedVehiclesBody();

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

    return BlocBuilder<VehiclesCubit, VehiclesState>(
      builder: (context, state) {
        final vehicles = state.vehicles;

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
              ...vehicles.map(
                (vehicle) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _VehicleItemCard(
                    vehicle: vehicle,
                    onEdit: () => _openAddEditVehicle(
                      context,
                      vehicleToEdit: vehicle,
                    ),
                    onDelete: () => _confirmDelete(context, vehicle),
                  ),
                ),
              ),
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
  const _VehicleItemCard({
    required this.vehicle,
    required this.onEdit,
    required this.onDelete,
  });

  final VehicleModel vehicle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
          SizedBox(
            width: 66.w,
            height: 44.h,
            child: Image.asset(
              vehicle.color.assetPath,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: 10.w),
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
                        vehicle.color.label,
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onEdit,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                icon: Icon(
                  IconsaxPlusLinear.edit_2,
                  size: 18.r,
                  color: palette.textSecondary,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                icon: Icon(
                  IconsaxPlusLinear.trash,
                  size: 18.r,
                  color: palette.accentDanger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
