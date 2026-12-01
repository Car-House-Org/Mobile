import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class StaticMapPreviewCard extends StatelessWidget {
  const StaticMapPreviewCard({
    super.key,
    required this.onOpenMapTap,
  });

  final VoidCallback onOpenMapTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 130.h,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _VectorMapPlaceholderPainter(
              roadColor: palette.borderSubtle,
              arteryColor: palette.brandPrimary.withValues(
                alpha: isDark ? 0.22 : 0.16,
              ),
              blockColor: isDark
                  ? palette.bgPrimary.withValues(alpha: 0.45)
                  : palette.borderSubtle.withValues(alpha: 0.35),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(6.r),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.accentDanger.withValues(alpha: 0.18),
                  ),
                  child: Icon(
                    IconsaxPlusBold.location,
                    size: 28.r,
                    color: palette.accentDanger,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 10.w,
            bottom: 10.h,
            child: Material(
              color: isDark ? palette.bgPrimary : palette.bgSurface,
              borderRadius: BorderRadius.circular(100.r),
              child: InkWell(
                onTap: onOpenMapTap,
                borderRadius: BorderRadius.circular(100.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(color: palette.borderSubtle, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        IconsaxPlusBold.send_2,
                        size: 14.r,
                        color: palette.brandPrimary,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Open in Map',
                        style: textTheme.labelSmall?.copyWith(
                          color: palette.brandPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VectorMapPlaceholderPainter extends CustomPainter {
  const _VectorMapPlaceholderPainter({
    required this.roadColor,
    required this.arteryColor,
    required this.blockColor,
  });

  final Color roadColor;
  final Color arteryColor;
  final Color blockColor;

  @override
  void paint(Canvas canvas, Size size) {
    final blockPaint = Paint()..color = blockColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.12, size.width * 0.25,
            size.height * 0.34),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.66, size.height * 0.16, size.width * 0.26,
            size.height * 0.3),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.14, size.height * 0.62, size.width * 0.28,
            size.height * 0.26),
        const Radius.circular(6),
      ),
      blockPaint,
    );

    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (final yFactor in [0.28, 0.55, 0.8]) {
      final y = size.height * yFactor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }

    for (final xFactor in [0.2, 0.48, 0.76]) {
      final x = size.width * xFactor;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    final arteryPaint = Paint()
      ..color = arteryColor
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.38,
        size.height * 0.52,
        size.width,
        size.height * 0.24,
      );
    canvas.drawPath(routePath, arteryPaint);
  }

  @override
  bool shouldRepaint(covariant _VectorMapPlaceholderPainter oldDelegate) {
    return oldDelegate.roadColor != roadColor ||
        oldDelegate.arteryColor != arteryColor ||
        oldDelegate.blockColor != blockColor;
  }
}
