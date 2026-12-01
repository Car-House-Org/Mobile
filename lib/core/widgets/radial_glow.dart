import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class RadialGlow extends StatelessWidget {
  const RadialGlow({
    super.key,
    required this.child,
    required this.size,
    this.opacity = 0.28,
  });

  final Widget child;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) {
      return child;
    }

    final palette = AppColors.of(context);

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          width: size,
          height: size,
          child: IgnorePointer(
            child: CustomPaint(
              painter: _DiffusedGlowPainter(
                color: palette.brandPrimary,
                opacity: opacity,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DiffusedGlowPainter extends CustomPainter {
  const _DiffusedGlowPainter({
    required this.color,
    required this.opacity,
  });

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final coreRadius = size.shortestSide * 0.14;
    final blurSigma = size.shortestSide * 0.12;

    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);

    canvas.drawCircle(center, coreRadius, paint);
  }

  @override
  bool shouldRepaint(covariant _DiffusedGlowPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.opacity != opacity;
  }
}
