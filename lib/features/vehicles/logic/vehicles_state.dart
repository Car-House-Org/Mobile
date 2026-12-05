import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:equatable/equatable.dart';

enum AddVehicleStatus { initial, saving, saved, failure }

class VehiclesState extends Equatable {
  const VehiclesState({
    this.vehicles = const [],
    this.isLoading = false,
  });

  final List<VehicleModel> vehicles;
  final bool isLoading;

  VehiclesState copyWith({
    List<VehicleModel>? vehicles,
    bool? isLoading,
  }) {
    return VehiclesState(
      vehicles: vehicles ?? this.vehicles,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [vehicles, isLoading];
}

class AddVehicleState extends Equatable {
  const AddVehicleState({
    this.plateLetters = '',
    this.plateNumbers = '',
    this.selectedModel = '',
    this.selectedColorValue = AppColors.vehicleBlueValue,
    this.selectedColorName = 'Blue',
    this.isDefault = true,
    this.isDefaultLocked = false,
    this.plateError,
    this.modelError,
    this.status = AddVehicleStatus.initial,
  });

  final String plateLetters;
  final String plateNumbers;
  final String selectedModel;
  final int selectedColorValue;
  final String selectedColorName;
  final bool isDefault;
  final bool isDefaultLocked;
  final String? plateError;
  final String? modelError;
  final AddVehicleStatus status;

  AddVehicleState copyWith({
    String? plateLetters,
    String? plateNumbers,
    String? selectedModel,
    int? selectedColorValue,
    String? selectedColorName,
    bool? isDefault,
    bool? isDefaultLocked,
    String? plateError,
    bool clearPlateError = false,
    String? modelError,
    bool clearModelError = false,
    AddVehicleStatus? status,
  }) {
    return AddVehicleState(
      plateLetters: plateLetters ?? this.plateLetters,
      plateNumbers: plateNumbers ?? this.plateNumbers,
      selectedModel: selectedModel ?? this.selectedModel,
      selectedColorValue: selectedColorValue ?? this.selectedColorValue,
      selectedColorName: selectedColorName ?? this.selectedColorName,
      isDefault: isDefault ?? this.isDefault,
      isDefaultLocked: isDefaultLocked ?? this.isDefaultLocked,
      plateError: clearPlateError ? null : (plateError ?? this.plateError),
      modelError: clearModelError ? null : (modelError ?? this.modelError),
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        plateLetters,
        plateNumbers,
        selectedModel,
        selectedColorValue,
        selectedColorName,
        isDefault,
        isDefaultLocked,
        plateError,
        modelError,
        status,
      ];
}
