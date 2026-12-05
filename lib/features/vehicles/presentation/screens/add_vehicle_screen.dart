import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/onboarding_step_progress.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_cubit.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_state.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/egyptian_plate_input.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/vehicle_color_selector.dart';
import 'package:car_house_app/features/vehicles/presentation/widgets/vehicle_model_picker_sheet.dart';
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

  bool get _isEditMode => widget.vehicleToEdit != null;

  bool _hasChanges(AddVehicleState state) {
    final existing = widget.vehicleToEdit;
    if (existing == null) {
      return true;
    }
    return state.plateLetters != existing.plateLetters ||
        state.plateNumbers != existing.plateNumbers ||
        state.selectedModel.trim() != existing.model.trim() ||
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

  Future<void> _pickModel(AddVehicleState state) async {
    FocusScope.of(context).unfocus();
    final picked = await showVehicleModelPickerSheet(
      context,
      selectedModel: state.selectedModel,
    );
    if (picked != null && mounted) {
      context.read<AddVehicleCubit>().selectModel(picked);
    }
  }

  void _onSave() {
    final cubit = context.read<AddVehicleCubit>();
    final isPlateValid = cubit.validatePlate();
    final isModelValid = cubit.validateModel();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isPlateValid || !isModelValid || !isFormValid) {
      return;
    }

    final currentUser = context.read<SessionCubit>().currentUser;
    if (currentUser == null) {
      context.go(Routes.signIn);
      return;
    }

    FocusScope.of(context).unfocus();
    cubit.saveVehicle(userId: currentUser.id);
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
      child: BlocBuilder<AddVehicleCubit, AddVehicleState>(
        builder: (context, state) {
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
              title: Text(_isEditMode ? 'Edit Vehicle' : 'Add New Vehicle'),
              actions: [
                if (widget.isOnboardingFlow && !_isEditMode)
                  Padding(
                    padding: EdgeInsets.only(
                      right: AppSpacing.horizontalSmallGap,
                    ),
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
            body: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.standardGap,
                AppSpacing.screenHorizontalPadding,
                24.h,
              ),
              child: Form(
                key: _formKey,
                child: Column(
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
                    _VehicleModelSelectorField(
                      selectedModel: state.selectedModel,
                      errorText: state.modelError,
                      onTap: () => _pickModel(state),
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
                  ],
                ),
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
                    text: _isEditMode ? 'Update Vehicle' : 'Save Vehicle',
                    isLoading: state.status == AddVehicleStatus.saving,
                    onPressed: _hasChanges(state) ? _onSave : null,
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

class _VehicleModelSelectorField extends StatelessWidget {
  const _VehicleModelSelectorField({
    required this.selectedModel,
    required this.onTap,
    this.errorText,
  });

  final String selectedModel;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasValue = selectedModel.trim().isNotEmpty;
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Vehicle Model',
          style: textTheme.labelMedium?.copyWith(color: palette.textPrimary),
        ),
        SizedBox(height: AppSpacing.smallGap),
        Material(
          color: palette.bgSurface,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color:
                      hasError ? palette.accentDanger : palette.borderSubtle,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    IconsaxPlusLinear.car,
                    size: 20.r,
                    color: palette.textSecondary,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      hasValue
                          ? selectedModel
                          : 'Select vehicle brand & model',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: hasValue
                            ? palette.textPrimary
                            : palette.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    IconsaxPlusLinear.arrow_down_1,
                    size: 18.r,
                    color: palette.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          SizedBox(height: 6.h),
          Padding(
            padding: EdgeInsets.only(left: 12.w),
            child: Text(
              errorText!,
              style: textTheme.bodySmall?.copyWith(
                color: palette.accentDanger,
              ),
            ),
          ),
        ],
      ],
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
