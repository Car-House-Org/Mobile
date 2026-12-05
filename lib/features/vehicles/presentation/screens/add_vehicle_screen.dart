import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/core/widgets/onboarding_step_progress.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_cubit.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_state.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/egyptian_plate_input.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/vehicle_color_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class AddVehicleArgs {
  const AddVehicleArgs({
    this.isOnboardingFlow = false,
    this.vehicleToEdit,
  });

  final bool isOnboardingFlow;
  final VehicleModel? vehicleToEdit;
}

class AddVehicleScreen extends StatelessWidget {
  const AddVehicleScreen({
    super.key,
    this.isOnboardingFlow = false,
    this.vehicleToEdit,
  });

  final bool isOnboardingFlow;
  final VehicleModel? vehicleToEdit;

  @override
  Widget build(BuildContext context) {
    final userId = context.read<SessionCubit>().currentUser?.id;
    final hasExistingVehicles = userId != null &&
        MockVehicleRepository.instance.getVehiclesForUser(userId).isNotEmpty;

    return BlocProvider<AddVehicleCubit>(
      create: (_) => AddVehicleCubit(
        vehicleToEdit: vehicleToEdit,
        hasExistingVehicles: hasExistingVehicles,
      ),
      child: _AddVehicleView(
        isOnboardingFlow: vehicleToEdit == null && isOnboardingFlow,
        vehicleToEdit: vehicleToEdit,
      ),
    );
  }
}

class _AddVehicleView extends StatefulWidget {
  const _AddVehicleView({
    required this.isOnboardingFlow,
    this.vehicleToEdit,
  });

  final bool isOnboardingFlow;
  final VehicleModel? vehicleToEdit;

  @override
  State<_AddVehicleView> createState() => _AddVehicleViewState();
}

class _AddVehicleViewState extends State<_AddVehicleView> {
  final _formKey = GlobalKey<FormState>();
  final _modelController = TextEditingController();

  bool get _isEditMode => widget.vehicleToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.vehicleToEdit;
    if (existing != null) {
      _modelController.text = existing.model;
    }
    _modelController.addListener(_onModelChanged);
  }

  @override
  void dispose() {
    _modelController.removeListener(_onModelChanged);
    _modelController.dispose();
    super.dispose();
  }

  void _onModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  bool _hasChanges(AddVehicleState state) {
    final existing = widget.vehicleToEdit;
    if (existing == null) {
      return true;
    }
    return state.plateLetters != existing.plateLetters ||
        state.plateNumbers != existing.plateNumbers ||
        _modelController.text.trim() != existing.model.trim() ||
        state.selectedColorValue != existing.colorValue ||
        state.selectedColorName != existing.colorName ||
        state.isDefault != existing.isDefault;
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else if (widget.isOnboardingFlow) {
      context.go(Routes.completeProfile);
    } else {
      context.go(Routes.vehicles);
    }
  }

  void _onSave() {
    final cubit = context.read<AddVehicleCubit>();
    final isPlateValid = cubit.validatePlate();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isPlateValid || !isFormValid) {
      return;
    }

    final currentUser = context.read<SessionCubit>().currentUser;
    if (currentUser == null) {
      context.go(Routes.signIn);
      return;
    }

    FocusScope.of(context).unfocus();
    cubit.saveVehicle(
      userId: currentUser.id,
      model: _modelController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AddVehicleCubit, AddVehicleState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AddVehicleStatus.saved) {
          if (_isEditMode) {
            AppSnackBar.showSuccess(context, 'Vehicle updated successfully');
          }
          if (widget.isOnboardingFlow) {
            context.go(Routes.home);
          } else if (context.canPop()) {
            context.pop(true);
          } else {
            context.go(Routes.vehicles);
          }
        }
      },
      child: Scaffold(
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
          title: Text(_isEditMode ? 'Edit Vehicle' : 'Add New Vehicle'),
          actions: [
            if (widget.isOnboardingFlow && !_isEditMode)
              Padding(
                padding: EdgeInsets.only(right: AppSpacing.horizontalSmallGap),
                child: TextButton(
                  onPressed: () => context.go(Routes.home),
                  child: Text(
                    'Skip',
                    style: textTheme.labelMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontalPadding,
              vertical: AppSpacing.standardGap,
            ),
            child: Form(
              key: _formKey,
              child: BlocBuilder<AddVehicleCubit, AddVehicleState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.isOnboardingFlow && !_isEditMode) ...[
                        const OnboardingStepProgress(
                          currentStep: 2,
                          totalSteps: 2,
                        ),
                        SizedBox(height: AppSpacing.largeGap),
                      ],
                      EgyptianPlateInputCard(
                        plateLetters: state.plateLetters,
                        plateNumbers: state.plateNumbers,
                        errorText: state.plateError,
                        onLettersChanged: (letters) => context
                            .read<AddVehicleCubit>()
                            .updatePlateLetters(letters),
                        onNumbersChanged: (numbers) => context
                            .read<AddVehicleCubit>()
                            .updatePlateNumbers(numbers),
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      CustomTextField(
                        label: 'Vehicle Model',
                        hintText: 'e.g. Toyota Corolla',
                        prefixIcon: IconsaxPlusLinear.car,
                        controller: _modelController,
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Vehicle model is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      VehicleColorSelectorCard(
                        selectedColorValue: state.selectedColorValue,
                        selectedColorName: state.selectedColorName,
                        onColorSelected: (colorValue, colorName) => context
                            .read<AddVehicleCubit>()
                            .selectColor(
                              colorValue: colorValue,
                              colorName: colorName,
                            ),
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      _DefaultVehicleToggleCard(
                        value: state.isDefault,
                        onChanged: state.isDefaultLocked
                            ? null
                            : (value) => context
                                .read<AddVehicleCubit>()
                                .toggleDefault(value),
                      ),
                      SizedBox(height: AppSpacing.largeGap),
                      CustomPrimaryButton(
                        text: _isEditMode ? 'Update Vehicle' : 'Save Vehicle',
                        isLoading: state.status == AddVehicleStatus.saving,
                        onPressed: _hasChanges(state) ? _onSave : null,
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DefaultVehicleToggleCard extends StatelessWidget {
  const _DefaultVehicleToggleCard({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Set as default vehicle',
              style: textTheme.titleSmall?.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
