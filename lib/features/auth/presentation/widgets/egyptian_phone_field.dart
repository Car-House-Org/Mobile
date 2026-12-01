import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/utils/egyptian_phone_formatter.dart';
import 'package:car_house_app/features/auth/logic/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EgyptianPhoneField extends StatelessWidget {
  const EgyptianPhoneField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final borderRadius = BorderRadius.circular(12.r);

    final defaultBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: palette.borderSubtle, width: 1),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Phone Number',
          style: textTheme.labelMedium?.copyWith(color: palette.textPrimary),
        ),
        SizedBox(height: AppSpacing.smallGap),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          textInputAction: textInputAction,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            EgyptianPhoneFormatter(),
          ],
          validator: AuthCubit.validateEgyptianPhoneDigits,
          style: textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
          cursorColor: palette.brandPrimary,
          decoration: InputDecoration(
            hintText: '10 1234 5678',
            hintStyle: textTheme.bodyMedium?.copyWith(
              color: palette.textSecondary,
            ),
            filled: true,
            fillColor: palette.bgSurface,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 15.h,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 14.w, right: 12.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '+20',
                    style: textTheme.titleSmall?.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    width: 1.w,
                    height: 22.h,
                    color: palette.borderSubtle,
                  ),
                ],
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            border: defaultBorder,
            enabledBorder: defaultBorder,
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: palette.brandPrimary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: palette.accentDanger, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: palette.accentDanger, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
