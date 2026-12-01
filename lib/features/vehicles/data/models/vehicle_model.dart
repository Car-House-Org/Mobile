import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum VehicleColor {
  blue,
  grey,
  red,
  green,
  yellow,
  white,
  black;

  String get label {
    switch (this) {
      case VehicleColor.blue:
        return 'Blue';
      case VehicleColor.grey:
        return 'Grey';
      case VehicleColor.red:
        return 'Red';
      case VehicleColor.green:
        return 'Green';
      case VehicleColor.yellow:
        return 'Yellow';
      case VehicleColor.white:
        return 'White';
      case VehicleColor.black:
        return 'Black';
    }
  }

  String get assetPath {
    switch (this) {
      case VehicleColor.blue:
        return AppAssets.carBlue;
      case VehicleColor.grey:
        return AppAssets.carGrey;
      case VehicleColor.red:
        return AppAssets.carRed;
      case VehicleColor.green:
        return AppAssets.carGreen;
      case VehicleColor.yellow:
        return AppAssets.carYellow;
      case VehicleColor.white:
        return AppAssets.carWhite;
      case VehicleColor.black:
        return AppAssets.carBlack;
    }
  }

  Color get swatchColor {
    switch (this) {
      case VehicleColor.blue:
        return AppColors.vehicleBlue;
      case VehicleColor.grey:
        return AppColors.vehicleGrey;
      case VehicleColor.red:
        return AppColors.vehicleRed;
      case VehicleColor.green:
        return AppColors.vehicleGreen;
      case VehicleColor.yellow:
        return AppColors.vehicleYellow;
      case VehicleColor.white:
        return AppColors.vehicleWhite;
      case VehicleColor.black:
        return AppColors.vehicleBlack;
    }
  }
}

class VehicleModel extends Equatable {
  const VehicleModel({
    required this.id,
    required this.userId,
    required this.plateLetters,
    required this.plateNumbers,
    required this.model,
    required this.color,
    required this.isDefault,
  });

  final String id;
  final String userId;
  final String plateLetters;
  final String plateNumbers;
  final String model;
  final VehicleColor color;
  final bool isDefault;

  String get formattedPlate => '$plateLetters $plateNumbers';

  VehicleModel copyWith({
    String? id,
    String? userId,
    String? plateLetters,
    String? plateNumbers,
    String? model,
    VehicleColor? color,
    bool? isDefault,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      plateLetters: plateLetters ?? this.plateLetters,
      plateNumbers: plateNumbers ?? this.plateNumbers,
      model: model ?? this.model,
      color: color ?? this.color,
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
        color,
        isDefault,
      ];
}
