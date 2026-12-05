import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:flutter/foundation.dart';

class MockVehicleRepository {
  MockVehicleRepository._() {
    _seedDefaultVehicles();
  }

  static final MockVehicleRepository instance = MockVehicleRepository._();

  final List<VehicleModel> _vehicles = [];
  final ValueNotifier<int> changes = ValueNotifier<int>(0);
  int _nextId = 2;

  void _seedDefaultVehicles() {
    _vehicles
      ..clear()
      ..add(
        const VehicleModel(
          id: 'vehicle_1',
          userId: 'user_1',
          plateLetters: 'ABC',
          plateNumbers: '1234',
          model: 'Hyundai Elantra',
          colorValue: AppColors.vehicleWhiteValue,
          colorName: 'White',
          isDefault: true,
        ),
      );
    _nextId = 2;
    changes.value++;
  }

  void resetForTesting() {
    _seedDefaultVehicles();
  }

  String nextVehicleId() => 'vehicle_${_nextId++}';

  List<VehicleModel> getVehiclesForUser(String userId) {
    final userVehicles = _vehicles.where((v) => v.userId == userId).toList()
      ..sort((a, b) {
        if (a.isDefault == b.isDefault) {
          return 0;
        }
        return a.isDefault ? -1 : 1;
      });
    return List<VehicleModel>.unmodifiable(userVehicles);
  }

  Future<VehicleModel> addVehicle(VehicleModel vehicle) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final existingForUser = _vehicles
        .where((v) => v.userId == vehicle.userId)
        .toList();
    final shouldBeDefault = existingForUser.isEmpty || vehicle.isDefault;

    if (shouldBeDefault) {
      for (var i = 0; i < _vehicles.length; i++) {
        if (_vehicles[i].userId == vehicle.userId && _vehicles[i].isDefault) {
          _vehicles[i] = _vehicles[i].copyWith(isDefault: false);
        }
      }
    }

    final saved = vehicle.copyWith(
      id: vehicle.id.isEmpty ? nextVehicleId() : vehicle.id,
      isDefault: shouldBeDefault,
    );
    _vehicles.add(saved);
    changes.value++;
    return saved;
  }

  Future<VehicleModel> updateVehicle(VehicleModel updatedVehicle) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final index = _vehicles.indexWhere((v) => v.id == updatedVehicle.id);
    if (index == -1) {
      return addVehicle(updatedVehicle);
    }

    final userVehicles = _vehicles
        .where((v) => v.userId == updatedVehicle.userId)
        .toList();
    var effectiveDefault = updatedVehicle.isDefault;

    if (userVehicles.length == 1) {
      effectiveDefault = true;
    }

    if (effectiveDefault) {
      for (var i = 0; i < _vehicles.length; i++) {
        if (_vehicles[i].userId == updatedVehicle.userId &&
            _vehicles[i].id != updatedVehicle.id &&
            _vehicles[i].isDefault) {
          _vehicles[i] = _vehicles[i].copyWith(isDefault: false);
        }
      }
    }

    final saved = updatedVehicle.copyWith(isDefault: effectiveDefault);
    _vehicles[index] = saved;

    final hasAnyDefault = _vehicles.any(
      (v) => v.userId == updatedVehicle.userId && v.isDefault,
    );
    if (!hasAnyDefault) {
      final firstOtherIndex = _vehicles.indexWhere(
        (v) => v.userId == updatedVehicle.userId && v.id != updatedVehicle.id,
      );
      if (firstOtherIndex != -1) {
        _vehicles[firstOtherIndex] =
            _vehicles[firstOtherIndex].copyWith(isDefault: true);
      } else {
        _vehicles[index] = saved.copyWith(isDefault: true);
      }
    }

    changes.value++;
    return _vehicles[index];
  }

  Future<void> deleteVehicle(String vehicleId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final index = _vehicles.indexWhere((v) => v.id == vehicleId);
    if (index == -1) {
      return;
    }

    final removed = _vehicles.removeAt(index);
    if (removed.isDefault) {
      final firstRemainingIndex = _vehicles.indexWhere(
        (v) => v.userId == removed.userId,
      );
      if (firstRemainingIndex != -1) {
        _vehicles[firstRemainingIndex] = _vehicles[firstRemainingIndex]
            .copyWith(isDefault: true);
      }
    }
    changes.value++;
  }
}
