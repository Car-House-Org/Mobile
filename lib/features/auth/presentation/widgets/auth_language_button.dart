import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class AuthLanguageButton extends StatelessWidget {
  const AuthLanguageButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: palette.bgSurface,
      borderRadius: BorderRadius.circular(4.r),
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(4.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.r),
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                IconsaxPlusLinear.global,
                size: 16.r,
                color: palette.textPrimary,
              ),
              SizedBox(width: 6.w),
              Text(
                'العربية',
                style: textTheme.labelSmall?.copyWith(
                  color: palette.textPrimary,
                  fontFamily: AppTextStyles.arabicFontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
