import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class GuestAuthPrompt extends StatelessWidget {
  const GuestAuthPrompt({
    super.key,
    this.title = 'Sign In Required',
    required this.subtitle,
    this.icon = IconsaxPlusLinear.lock_1,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontalPadding,
            AppSpacing.largeGap,
            AppSpacing.screenHorizontalPadding,
            120.h,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 144.h).clamp(0.0, double.infinity),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80.w,
                    height: 80.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.bgSurface,
                      border: Border.all(color: palette.borderSubtle, width: 1),
                    ),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 34.r,
                        color: palette.brandPrimary,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.largeGap),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium,
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.extraLargeGap),
                  CustomPrimaryButton(
                    text: 'Sign In',
                    trailingIcon: IconsaxPlusLinear.login,
                    onPressed: () => context.push(Routes.signIn),
                  ),
                  SizedBox(height: 12.h),
                  TextButton(
                    onPressed: () => context.push(Routes.signUp),
                    child: Text(
                      'Create an Account',
                      style: textTheme.labelLarge?.copyWith(
                        color: palette.brandPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
