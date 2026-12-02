import 'dart:io';

import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    required this.size,
    this.avatarPath,
    this.textStyle,
  });

  final String initials;
  final double size;
  final String? avatarPath;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasValidFile =
        avatarPath != null && avatarPath!.isNotEmpty && File(avatarPath!).existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.brandPrimary.withValues(alpha: 0.14),
        border: Border.all(color: palette.brandPrimary, width: 1.5),
        image: hasValidFile
            ? DecorationImage(
                image: FileImage(File(avatarPath!)),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: hasValidFile
          ? null
          : Center(
              child: Text(
                initials,
                style: (textStyle ?? textTheme.headlineSmall)?.copyWith(
                  color: palette.brandPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: textStyle?.fontSize ?? (size * 0.34).sp,
                ),
              ),
            ),
    );
  }
}
