import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/features/auth/logic/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
  });

  final PasswordStrength strength;

  Color _resolveStrengthColor(AppColorPalette palette) {
    switch (strength) {
      case PasswordStrength.empty:
        return palette.textSecondary;
      case PasswordStrength.weak:
        return palette.accentDanger;
      case PasswordStrength.fair:
        return palette.accentWarning;
      case PasswordStrength.good:
        return palette.brandPrimary;
      case PasswordStrength.strong:
        return palette.accentAvailable;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final activeColor = _resolveStrengthColor(palette);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Password strength',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            Text(
              strength.label,
              style: textTheme.labelSmall?.copyWith(
                color: activeColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.smallGap),
        Row(
          children: List.generate(4, (index) {
            final isFilled = index < strength.level;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: 4.h,
                margin: EdgeInsets.only(right: index < 3 ? 6.w : 0),
                decoration: BoxDecoration(
                  color: isFilled ? activeColor : palette.borderSubtle,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
