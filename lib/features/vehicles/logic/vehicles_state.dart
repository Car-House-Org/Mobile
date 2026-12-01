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
    this.selectedColor = VehicleColor.blue,
    this.isDefault = true,
    this.plateError,
    this.status = AddVehicleStatus.initial,
  });

  final String plateLetters;
  final String plateNumbers;
  final VehicleColor selectedColor;
  final bool isDefault;
  final String? plateError;
  final AddVehicleStatus status;

  AddVehicleState copyWith({
    String? plateLetters,
    String? plateNumbers,
    VehicleColor? selectedColor,
    bool? isDefault,
    String? plateError,
    bool clearPlateError = false,
    AddVehicleStatus? status,
  }) {
    return AddVehicleState(
      plateLetters: plateLetters ?? this.plateLetters,
      plateNumbers: plateNumbers ?? this.plateNumbers,
      selectedColor: selectedColor ?? this.selectedColor,
      isDefault: isDefault ?? this.isDefault,
      plateError: clearPlateError ? null : (plateError ?? this.plateError),
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        plateLetters,
        plateNumbers,
        selectedColor,
        isDefault,
        plateError,
        status,
      ];
}
