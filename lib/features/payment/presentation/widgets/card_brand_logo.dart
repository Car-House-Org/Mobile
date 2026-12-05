import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardBrandLogo extends StatelessWidget {
  const CardBrandLogo({
    super.key,
    required this.brand,
    this.onDarkBackground = false,
    this.compact = false,
  });

  final CardBrand brand;
  final bool onDarkBackground;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    switch (brand) {
      case CardBrand.visa:
        return Text(
          'VISA',
          style: (compact
                  ? AppTextStyles.labelMedium
                  : AppTextStyles.headlineMedium)
              .copyWith(
            color: onDarkBackground
                ? AppColors.onBrandPrimary
                : palette.brandPrimary,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: compact ? 1.0 : 1.5,
          ),
        );
      case CardBrand.mastercard:
        return Semantics(
          label: 'MASTERCARD',
          child: CustomPaint(
            size: compact ? Size(32.w, 20.w) : Size(38.w, 24.w),
            painter: const _MastercardCirclesPainter(),
          ),
        );
      case CardBrand.meeza:
        final useLightForeground =
            onDarkBackground || Theme.of(context).brightness == Brightness.dark;
        final textColor = useLightForeground
            ? AppColors.onBrandPrimary
            : AppColors.meezaPurpleLight;

        return Semantics(
          label: 'MEEZA',
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomPaint(
                  size: compact ? Size(16.w, 13.w) : Size(22.w, 18.w),
                  painter: _MeezaRibbonPainter(
                    primaryColor: textColor,
                    accentColor: AppColors.meezaGold,
                  ),
                ),
                SizedBox(width: compact ? 4.w : 6.w),
                Text(
                  'meeza',
                  style: (compact
                          ? AppTextStyles.labelMedium
                          : AppTextStyles.titleMedium)
                      .copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }
}

class _MastercardCirclesPainter extends CustomPainter {
  const _MastercardCirclesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height / 2;
    final leftCenter = Offset(radius, radius);
    final rightCenter = Offset(size.width - radius, radius);

    final leftPath = Path()
      ..addOval(Rect.fromCircle(center: leftCenter, radius: radius));
    final rightPath = Path()
      ..addOval(Rect.fromCircle(center: rightCenter, radius: radius));
    final overlapPath = Path.combine(
      PathOperation.intersect,
      leftPath,
      rightPath,
    );

    canvas.drawPath(leftPath, Paint()..color = AppColors.mastercardRed);
    canvas.drawPath(rightPath, Paint()..color = AppColors.mastercardAmber);
    canvas.drawPath(overlapPath, Paint()..color = AppColors.mastercardBlend);
  }

  @override
  bool shouldRepaint(covariant _MastercardCirclesPainter oldDelegate) => false;
}

class _MeezaRibbonPainter extends CustomPainter {
  const _MeezaRibbonPainter({
    required this.primaryColor,
    required this.accentColor,
  });

  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.17;
    final primaryPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final padX = stroke * 0.65;
    final padY = stroke * 0.65;
    final left = padX;
    final right = size.width - padX;
    final top = padY;
    final bottom = size.height - padY;
    final centerX = size.width * 0.5;
    final midY = size.height * 0.62;

    final leftRibbon = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top)
      ..lineTo(centerX, midY);

    final rightRibbon = Path()
      ..moveTo(centerX * 0.88, midY * 0.88)
      ..lineTo(right, top)
      ..lineTo(right, bottom);

    canvas.drawPath(leftRibbon, primaryPaint);
    canvas.drawPath(rightRibbon, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _MeezaRibbonPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
