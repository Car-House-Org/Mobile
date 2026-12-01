import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.isObscured,
    required this.onPressed,
  });

  final bool isObscured;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        isObscured ? IconsaxPlusLinear.eye_slash : IconsaxPlusLinear.eye,
        size: 20.r,
        color: palette.textSecondary,
      ),
    );
  }
}
