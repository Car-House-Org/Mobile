import 'package:car_house_app/core/constants/app_assets.dart';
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
        return Semantics(
          label: 'MEEZA',
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.meezaBadgeWhite,
                borderRadius: BorderRadius.circular(6.r),
                border: onDarkBackground
                    ? null
                    : Border.all(color: palette.borderSubtle, width: 1),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: compact ? 48.w : 72.w,
                  maxHeight: compact ? 15.h : 20.h,
                ),
                child: Image.asset(
                  AppAssets.meezaLogo,
                  fit: BoxFit.contain,
                ),
              ),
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
