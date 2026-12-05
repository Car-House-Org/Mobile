import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:car_house_app/features/vehicles/data/repositories/mock_vehicle_repository.dart';
import 'package:car_house_app/features/vehicles/logic/vehicles_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VehiclesCubit extends Cubit<VehiclesState> {
  VehiclesCubit({
    required this.userId,
    MockVehicleRepository? repository,
  })  : _repository = repository ?? MockVehicleRepository.instance,
        super(const VehiclesState()) {
    _listener = loadVehicles;
    _repository.changes.addListener(_listener);
    loadVehicles();
  }

  final String userId;
  final MockVehicleRepository _repository;
  late final VoidCallback _listener;

  void loadVehicles() {
    if (isClosed) {
      return;
    }
    final list = _repository.getVehiclesForUser(userId);
    emit(state.copyWith(vehicles: list, isLoading: false));
  }

  Future<void> deleteVehicle(String vehicleId) async {
    await _repository.deleteVehicle(vehicleId);
  }

  @override
  Future<void> close() {
    _repository.changes.removeListener(_listener);
    return super.close();
  }
}

class AddVehicleCubit extends Cubit<AddVehicleState> {
  AddVehicleCubit({
    VehicleModel? vehicleToEdit,
    bool hasExistingVehicles = false,
    MockVehicleRepository? repository,
  })  : _vehicleToEdit = vehicleToEdit,
        _repository = repository ?? MockVehicleRepository.instance,
        super(
          vehicleToEdit != null
              ? AddVehicleState(
                  plateLetters: vehicleToEdit.plateLetters,
                  plateNumbers: vehicleToEdit.plateNumbers,
                  selectedModel: vehicleToEdit.model,
                  selectedColorValue: vehicleToEdit.colorValue,
                  selectedColorName: vehicleToEdit.colorName,
                  isDefault: vehicleToEdit.isDefault,
                  isDefaultLocked: false,
                )
              : AddVehicleState(
                  isDefault: !hasExistingVehicles,
                  isDefaultLocked: !hasExistingVehicles,
                ),
        );

  final VehicleModel? _vehicleToEdit;
  final MockVehicleRepository _repository;

  bool get isEditMode => _vehicleToEdit != null;

  void updatePlateLetters(String letters) {
    emit(
      state.copyWith(
        plateLetters: letters.toUpperCase(),
        clearPlateError: true,
        status: AddVehicleStatus.initial,
      ),
    );
  }

  void updatePlateNumbers(String numbers) {
    emit(
      state.copyWith(
        plateNumbers: numbers,
        clearPlateError: true,
        status: AddVehicleStatus.initial,
      ),
    );
  }

  void selectModel(String model) {
    emit(
      state.copyWith(
        selectedModel: model.trim(),
        clearModelError: true,
        status: AddVehicleStatus.initial,
      ),
    );
  }

  void selectColor({
    required int colorValue,
    required String colorName,
  }) {
    emit(
      state.copyWith(
        selectedColorValue: colorValue,
        selectedColorName: colorName,
      ),
    );
  }

  void toggleDefault(bool value) {
    if (state.isDefaultLocked) {
      return;
    }
    emit(state.copyWith(isDefault: value));
  }

  bool validatePlate() {
    if (state.plateLetters.isEmpty || state.plateNumbers.isEmpty) {
      emit(
        state.copyWith(
          plateError: 'Enter at least 1 letter and 1 number',
        ),
      );
      return false;
    }
    emit(state.copyWith(clearPlateError: true));
    return true;
  }

  bool validateModel() {
    if (state.selectedModel.trim().isEmpty) {
      emit(state.copyWith(modelError: 'Vehicle model is required'));
      return false;
    }
    emit(state.copyWith(clearModelError: true));
    return true;
  }

  Future<void> saveVehicle({
    required String userId,
    String? model,
  }) async {
    final effectiveModel = (model ?? state.selectedModel).trim();
    if (!validatePlate() || effectiveModel.isEmpty) {
      if (effectiveModel.isEmpty) {
        validateModel();
      }
      return;
    }

    emit(
      state.copyWith(
        status: AddVehicleStatus.saving,
        clearPlateError: true,
        clearModelError: true,
      ),
    );

    if (_vehicleToEdit != null) {
      final updated = _vehicleToEdit.copyWith(
        plateLetters: state.plateLetters,
        plateNumbers: state.plateNumbers,
        model: effectiveModel,
        colorValue: state.selectedColorValue,
        colorName: state.selectedColorName,
        isDefault: state.isDefault,
      );
      await _repository.updateVehicle(updated);
    } else {
      final vehicle = VehicleModel(
        id: _repository.nextVehicleId(),
        userId: userId,
        plateLetters: state.plateLetters,
        plateNumbers: state.plateNumbers,
        model: effectiveModel,
        colorValue: state.selectedColorValue,
        colorName: state.selectedColorName,
        isDefault: state.isDefault,
      );
      await _repository.addVehicle(vehicle);
    }

    if (isClosed) {
      return;
    }
    emit(state.copyWith(status: AddVehicleStatus.saved));
  }
}
