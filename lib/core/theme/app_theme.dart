import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(
    brightness: Brightness.light,
    palette: AppColors.lightPalette,
  );

  static ThemeData get darkTheme => _buildTheme(
    brightness: Brightness.dark,
    palette: AppColors.darkPalette,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColorPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.brandPrimary,
      onPrimary: AppColors.onBrandPrimary,
      secondary: palette.accentAvailable,
      onSecondary: AppColors.onBrandPrimary,
      tertiary: palette.accentWarning,
      onTertiary: AppColors.onBrandPrimary,
      error: palette.accentDanger,
      onError: AppColors.onBrandPrimary,
      surface: palette.bgSurface,
      onSurface: palette.textPrimary,
      onSurfaceVariant: palette.textSecondary,
      surfaceContainerLowest: palette.bgPrimary,
      surfaceContainerLow: palette.bgSurface,
      surfaceContainer: palette.bgSurface,
      surfaceContainerHigh: palette.bgSurface,
      surfaceContainerHighest: palette.bgSurface,
      outline: palette.borderSubtle,
      outlineVariant: palette.borderSubtle,
    );

    final textTheme = TextTheme(
      displayLarge: AppTextStyles.displayLarge.copyWith(
        color: palette.textPrimary,
      ),
      displayMedium: AppTextStyles.displayMedium.copyWith(
        color: palette.textPrimary,
      ),
      headlineLarge: AppTextStyles.headlineLarge.copyWith(
        color: palette.textPrimary,
      ),
      headlineMedium: AppTextStyles.headlineMedium.copyWith(
        color: palette.textPrimary,
      ),
      headlineSmall: AppTextStyles.headlineSmall.copyWith(
        color: palette.textPrimary,
      ),
      titleLarge: AppTextStyles.titleLarge.copyWith(color: palette.textPrimary),
      titleMedium: AppTextStyles.titleMedium.copyWith(
        color: palette.textPrimary,
      ),
      titleSmall: AppTextStyles.titleSmall.copyWith(color: palette.textPrimary),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(color: palette.textPrimary),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(color: palette.textPrimary),
      bodySmall: AppTextStyles.bodySmall.copyWith(color: palette.textSecondary),
      labelLarge: AppTextStyles.labelLarge.copyWith(color: palette.textPrimary),
      labelMedium: AppTextStyles.labelMedium.copyWith(
        color: palette.textPrimary,
      ),
      labelSmall: AppTextStyles.labelSmall.copyWith(
        color: palette.textSecondary,
      ),
    );

    final outlineInputBorder = OutlineInputBorder(
      borderRadius: AppSpacing.buttonBorderRadius,
      borderSide: BorderSide(color: palette.borderSubtle, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTextStyles.fontFamily,
      fontFamilyFallback: AppTextStyles.fontFamilyFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bgPrimary,
      canvasColor: palette.bgPrimary,
      cardColor: palette.bgSurface,
      dividerColor: palette.borderSubtle,
      textTheme: textTheme,
      extensions: [palette],
      iconTheme: IconThemeData(color: palette.textPrimary, size: 24.r),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.bgPrimary,
        foregroundColor: palette.textPrimary,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.titleLarge.copyWith(
          color: palette.textPrimary,
        ),
        iconTheme: IconThemeData(color: palette.textPrimary, size: 24.r),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: AppColors.transparent,
          systemNavigationBarDividerColor: AppColors.transparent,
          systemNavigationBarContrastEnforced: false,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.bgSurface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.cardBorderRadius,
          side: BorderSide(color: palette.borderSubtle, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.brandPrimary,
          foregroundColor: AppColors.onBrandPrimary,
          disabledBackgroundColor: palette.borderSubtle,
          disabledForegroundColor: palette.textSecondary,
          elevation: 0,
          minimumSize: Size(double.infinity, 52.h),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.horizontalScreenPadding,
            vertical: 14.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.buttonBorderRadius,
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.brandPrimary,
          foregroundColor: AppColors.onBrandPrimary,
          disabledBackgroundColor: palette.borderSubtle,
          disabledForegroundColor: palette.textSecondary,
          elevation: 0,
          minimumSize: Size(double.infinity, 52.h),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.horizontalScreenPadding,
            vertical: 14.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.buttonBorderRadius,
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.borderSubtle, width: 1),
          minimumSize: Size(double.infinity, 52.h),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.horizontalScreenPadding,
            vertical: 14.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.buttonBorderRadius,
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.brandPrimary,
          textStyle: AppTextStyles.labelMedium,
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.buttonBorderRadius,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.bgSurface,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: palette.textSecondary,
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: palette.textSecondary,
        ),
        floatingLabelStyle: AppTextStyles.labelSmall.copyWith(
          color: palette.brandPrimary,
        ),
        errorStyle: AppTextStyles.bodySmall.copyWith(
          color: palette.accentDanger,
        ),
        prefixIconColor: palette.textSecondary,
        suffixIconColor: palette.textSecondary,
        border: outlineInputBorder,
        enabledBorder: outlineInputBorder,
        disabledBorder: outlineInputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.buttonBorderRadius,
          borderSide: BorderSide(color: palette.brandPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.buttonBorderRadius,
          borderSide: BorderSide(color: palette.accentDanger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppSpacing.buttonBorderRadius,
          borderSide: BorderSide(color: palette.accentDanger, width: 1.5),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: palette.bgSurface,
        selectedItemColor: palette.brandPrimary,
        unselectedItemColor: palette.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: AppTextStyles.labelSmall,
        unselectedLabelStyle: AppTextStyles.labelSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.bgSurface,
        surfaceTintColor: AppColors.transparent,
        indicatorColor: palette.brandPrimary.withValues(alpha: 0.14),
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? palette.brandPrimary : palette.textSecondary,
            size: 24.r,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return AppTextStyles.labelSmall.copyWith(
            color: isSelected ? palette.brandPrimary : palette.textSecondary,
          );
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.bgSurface,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.cardRadius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.bgSurface,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.cardBorderRadius,
        ),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(
          color: palette.textPrimary,
        ),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: palette.textSecondary,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.bgSurface,
        selectedColor: palette.brandPrimary.withValues(alpha: 0.15),
        disabledColor: palette.borderSubtle,
        side: BorderSide(color: palette.borderSubtle, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.buttonBorderRadius,
        ),
        labelStyle: AppTextStyles.labelSmall.copyWith(
          color: palette.textPrimary,
        ),
        secondaryLabelStyle: AppTextStyles.labelSmall.copyWith(
          color: palette.brandPrimary,
        ),
        brightness: brightness,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.bgSurface,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: palette.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.buttonBorderRadius,
          side: BorderSide(color: palette.borderSubtle, width: 1),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.onBrandPrimary;
          }
          return palette.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.brandPrimary;
          }
          return palette.borderSubtle;
        }),
        trackOutlineColor: WidgetStateProperty.all(AppColors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.brandPrimary;
          }
          return AppColors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.onBrandPrimary),
        side: BorderSide(color: palette.borderSubtle, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4.r),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.brandPrimary;
          }
          return palette.textSecondary;
        }),
      ),
    );
  }
}
