import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/bookings/presentation/screens/booking_checkout_screen.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/booking_vehicle_selector.dart';
import 'package:car_house_app/features/bookings/presentation/widgets/floor_selection_card.dart';
import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SelectFloorScreen extends StatefulWidget {
  const SelectFloorScreen({
    super.key,
    required this.garageId,
  });

  final String garageId;

  @override
  State<SelectFloorScreen> createState() => _SelectFloorScreenState();
}

class _SelectFloorScreenState extends State<SelectFloorScreen> {
  String? _selectedFloorId;
  String? _selectedVehicleId;
  List<VehicleModel> _vehicles = const [];

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  void _loadVehicles() {
    final userId = context.read<SessionCubit>().currentUser?.id;
    if (userId == null) {
      _vehicles = const [];
      _selectedVehicleId = null;
      return;
    }
    final list = MockVehicleRepository.instance.getVehiclesForUser(userId);
    _vehicles = list;
    if (list.isEmpty) {
      _selectedVehicleId = null;
    } else if (_selectedVehicleId == null ||
        !list.any((v) => v.id == _selectedVehicleId)) {
      _selectedVehicleId = list.first.id;
    }
  }

  Future<void> _onAddVehicle() async {
    await context.push(Routes.addVehicle);
    if (!mounted) {
      return;
    }
    setState(_loadVehicles);
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  void _onContinue(
    GarageModel garage,
    FloorModel floor,
    VehicleModel vehicle,
  ) {
    context.push(
      Routes.bookingCheckout,
      extra: BookingCheckoutArgs(
        garage: garage,
        floor: floor,
        vehicle: vehicle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final garage = context.watch<HomeCubit>().state.garageById(widget.garageId) ??
        MockGarageRepository.instance.getGarageById(widget.garageId);

    if (garage == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _onBack,
            icon: Icon(
              IconsaxPlusLinear.arrow_left,
              size: 22.r,
              color: palette.textPrimary,
            ),
          ),
          centerTitle: true,
          title: const Text('Select Floor'),
        ),
        body: Center(
          child: Text('Garage not found', style: textTheme.titleMedium),
        ),
      );
    }

    FloorModel? selectedFloor;
    for (final floor in garage.floors) {
      if (floor.id == _selectedFloorId && !floor.isFull) {
        selectedFloor = floor;
        break;
      }
    }

    VehicleModel? selectedVehicle;
    for (final vehicle in _vehicles) {
      if (vehicle.id == _selectedVehicleId) {
        selectedVehicle = vehicle;
        break;
      }
    }

    final canContinue = selectedFloor != null && selectedVehicle != null;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: _onBack,
          icon: Icon(
            IconsaxPlusLinear.arrow_left,
            size: 22.r,
            color: palette.textPrimary,
          ),
        ),
        centerTitle: true,
        title: const Text('Select Floor'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontalPadding,
          12.h,
          AppSpacing.screenHorizontalPadding,
          24.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GarageSummaryStrip(garage: garage),
            SizedBox(height: AppSpacing.largeGap),
            Text('Choose a Parking Floor', style: textTheme.titleMedium),
            SizedBox(height: 12.h),
            ...List.generate(garage.floors.length, (index) {
              final floor = garage.floors[index];
              final isSelected = selectedFloor?.id == floor.id;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < garage.floors.length - 1 ? 10.h : 0,
                ),
                child: FloorSelectionCard(
                  floor: floor,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      _selectedFloorId = floor.id;
                    });
                  },
                ),
              );
            }),
            SizedBox(height: AppSpacing.largeGap),
            BookingVehicleSelector(
              vehicles: _vehicles,
              selectedVehicleId: selectedVehicle?.id,
              onSelectVehicle: (vehicle) {
                setState(() {
                  _selectedVehicleId = vehicle.id;
                });
              },
              onAddVehicle: _onAddVehicle,
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.bgSurface,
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
              16.h,
            ),
            child: CustomPrimaryButton(
              text: 'Continue to Checkout',
              onPressed: canContinue
                  ? () => _onContinue(garage, selectedFloor!, selectedVehicle!)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _GarageSummaryStrip extends StatelessWidget {
  const _GarageSummaryStrip({required this.garage});

  final GarageModel garage;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: palette.brandPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Icon(
                IconsaxPlusBold.building_4,
                size: 20.r,
                color: palette.brandPrimary,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  garage.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(
                      IconsaxPlusLinear.location,
                      size: 13.r,
                      color: palette.textSecondary,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        garage.area,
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
          SizedBox(width: 10.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: palette.brandPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: Text(
              '${garage.pricePerHour} EGP/hr',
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
