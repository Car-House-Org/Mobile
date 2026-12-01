import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';
import 'package:car_house_app/core/widgets/radial_glow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    super.key,
    required this.heading,
    this.logoSubtitle,
  });

  final String heading;
  final String? logoSubtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final logoPath =
        isDark ? AppAssets.carhouseLogoDark : AppAssets.carhouseLogoLight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RadialGlow(
          size: 280.r,
          child: Image.asset(
            logoPath,
            width: 112.w,
            height: 112.h,
            fit: BoxFit.contain,
          ),
        ),
        if (logoSubtitle != null) ...[
          SizedBox(height: 6.h),
          Text(
            logoSubtitle!,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
        SizedBox(height: AppSpacing.standardGap),
        Text(
          heading,
          textAlign: TextAlign.center,
          style: textTheme.headlineLarge,
        ),
        SizedBox(height: 6.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(
                color: palette.brandPrimary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: palette.brandPrimary.withValues(alpha: 0.65),
                    blurRadius: 10.r,
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: palette.brandPrimary.withValues(alpha: 0.3),
                    blurRadius: 20.r,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              'SMART PARKING, SIMPLIFIED.',
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
