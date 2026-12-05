import 'dart:math' as math;

import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:flutter/material.dart';

class TintedCarPreview extends StatelessWidget {
  const TintedCarPreview({
    super.key,
    required this.colorValue,
    this.width,
    this.height,
  });

  final int colorValue;
  final double? width;
  final double? height;

  Color _effectiveTintColor(bool isDark) {
    final baseColor = Color(colorValue);
    final hsl = HSLColor.fromColor(baseColor);
    final minLightness = isDark ? 0.28 : 0.23;
    if (hsl.lightness < minLightness) {
      return hsl.withLightness(minLightness).toColor();
    }
    return baseColor;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tintColor = _effectiveTintColor(isDark);
    final isPureDark = HSLColor.fromColor(Color(colorValue)).lightness < 0.22;

    final carImage = Image.asset(
      AppAssets.carWhite,
      width: width,
      height: height,
      fit: BoxFit.contain,
    );

    if (isPureDark && isDark) {
      final boostedLightness = math.max(
        0.30,
        HSLColor.fromColor(Color(colorValue)).lightness,
      );
      final boostedColor = HSLColor.fromColor(Color(colorValue))
          .withLightness(boostedLightness)
          .toColor();
      return ColorFiltered(
        colorFilter: ColorFilter.mode(boostedColor, BlendMode.modulate),
        child: carImage,
      );
    }

    return ColorFiltered(
      colorFilter: ColorFilter.mode(tintColor, BlendMode.modulate),
      child: carImage,
    );
  }
}
