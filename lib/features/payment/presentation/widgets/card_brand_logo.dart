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
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8.w : 10.w,
            vertical: compact ? 3.h : 4.h,
          ),
          decoration: BoxDecoration(
            color: AppColors.meezaAccent.withValues(
              alpha: onDarkBackground ? 0.2 : 0.14,
            ),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: AppColors.meezaAccent.withValues(alpha: 0.55),
              width: 1,
            ),
          ),
          child: Text(
            'meeza',
            style: (compact
                    ? AppTextStyles.labelSmall
                    : AppTextStyles.titleSmall)
                .copyWith(
              color: onDarkBackground
                  ? AppColors.onBrandPrimary
                  : AppColors.meezaCardEnd,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.8,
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
