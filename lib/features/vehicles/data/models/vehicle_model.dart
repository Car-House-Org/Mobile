import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class VehicleColorPreset extends Equatable {
  const VehicleColorPreset({
    required this.name,
    required this.colorValue,
  });

  final String name;
  final int colorValue;

  Color get color => Color(colorValue);

  static const List<VehicleColorPreset> presets = [
    VehicleColorPreset(
      name: 'White',
      colorValue: AppColors.vehicleWhiteValue,
    ),
    VehicleColorPreset(
      name: 'Black',
      colorValue: AppColors.vehicleBlackValue,
    ),
    VehicleColorPreset(
      name: 'Silver',
      colorValue: AppColors.vehicleSilverValue,
    ),
    VehicleColorPreset(
      name: 'Dark Grey',
      colorValue: AppColors.vehicleDarkGreyValue,
    ),
    VehicleColorPreset(
      name: 'Red',
      colorValue: AppColors.vehicleRedValue,
    ),
    VehicleColorPreset(
      name: 'Maroon',
      colorValue: AppColors.vehicleMaroonValue,
    ),
    VehicleColorPreset(
      name: 'Blue',
      colorValue: AppColors.vehicleBlueValue,
    ),
    VehicleColorPreset(
      name: 'Navy',
      colorValue: AppColors.vehicleNavyValue,
    ),
    VehicleColorPreset(
      name: 'Petrol',
      colorValue: AppColors.vehiclePetrolValue,
    ),
    VehicleColorPreset(
      name: 'Green',
      colorValue: AppColors.vehicleGreenValue,
    ),
    VehicleColorPreset(
      name: 'Beige',
      colorValue: AppColors.vehicleBeigeValue,
    ),
    VehicleColorPreset(
      name: 'Brown',
      colorValue: AppColors.vehicleBrownValue,
    ),
    VehicleColorPreset(
      name: 'Gold',
      colorValue: AppColors.vehicleGoldValue,
    ),
    VehicleColorPreset(
      name: 'Orange',
      colorValue: AppColors.vehicleOrangeValue,
    ),
  ];

  static bool isPresetValue(int colorValue) {
    return presets.any((preset) => preset.colorValue == colorValue);
  }

  static String resolveColorName(int colorValue) {
    for (final preset in presets) {
      if (preset.colorValue == colorValue) {
        return preset.name;
      }
    }
    return 'White';
  }

  @override
  List<Object?> get props => [name, colorValue];
}

class VehicleModel extends Equatable {
  const VehicleModel({
    required this.id,
    required this.userId,
    required this.plateLetters,
    required this.plateNumbers,
    required this.model,
    required this.colorValue,
    required this.colorName,
    required this.isDefault,
  });

  final String id;
  final String userId;
  final String plateLetters;
  final String plateNumbers;
  final String model;
  final int colorValue;
  final String colorName;
  final bool isDefault;

  Color get color => Color(colorValue);

  String get formattedPlate => '$plateLetters $plateNumbers';

  String get hexCode =>
      '#${(colorValue & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  VehicleModel copyWith({
    String? id,
    String? userId,
    String? plateLetters,
    String? plateNumbers,
    String? model,
    int? colorValue,
    String? colorName,
    bool? isDefault,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      plateLetters: plateLetters ?? this.plateLetters,
      plateNumbers: plateNumbers ?? this.plateNumbers,
      model: model ?? this.model,
      colorValue: colorValue ?? this.colorValue,
      colorName: colorName ?? this.colorName,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        plateLetters,
        plateNumbers,
        model,
        colorValue,
        colorName,
        isDefault,
      ];
}
