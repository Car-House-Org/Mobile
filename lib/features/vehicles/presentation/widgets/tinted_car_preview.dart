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

  Color _resolveEffectiveBodyColor() {
    final baseColor = Color(colorValue);
    final hsl = HSLColor.fromColor(baseColor);
    if (hsl.lightness < 0.16) {
      return hsl.withLightness(0.16).toColor();
    }
    return baseColor;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBodyColor = _resolveEffectiveBodyColor();

    return Stack(
      alignment: Alignment.center,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            effectiveBodyColor,
            BlendMode.modulate,
          ),
          child: Image.asset(
            AppAssets.carBody,
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
        ),
        Image.asset(
          AppAssets.carOverlay,
          width: width,
          height: height,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}
