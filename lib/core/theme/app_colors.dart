import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color transparent = Color(0x00000000);
  static const Color shadow = Color(0xFF000000);
  static const Color onBrandPrimary = Color(0xFFFFFFFF);
  static const Color brandPrimary = Color(0xFF00ACEF);

  static const int vehicleWhiteValue = 0xFFF8FAFC;
  static const int vehicleBlackValue = 0xFF1C1F26;
  static const int vehicleSilverValue = 0xFFC8CDD4;
  static const int vehicleDarkGreyValue = 0xFF5A6270;
  static const int vehicleRedValue = 0xFFD62828;
  static const int vehicleMaroonValue = 0xFF781C2E;
  static const int vehicleBlueValue = 0xFF1D63ED;
  static const int vehicleNavyValue = 0xFF1B3168;
  static const int vehiclePetrolValue = 0xFF1F6E7A;
  static const int vehicleGreenValue = 0xFF1E7E4A;
  static const int vehicleBeigeValue = 0xFFD2B98B;
  static const int vehicleBrownValue = 0xFF6D4428;
  static const int vehicleGoldValue = 0xFFC79C3E;
  static const int vehicleOrangeValue = 0xFFE36414;

  static const Color plateHeaderBlue = Color(0xFF0066CC);
  static const Color plateBackground = Color(0xFFFFFFFF);
  static const Color plateCharacters = Color(0xFF0F172A);
  static const Color plateBorder = Color(0xFFCBD5E1);
  static const Color starRating = Color(0xFFF59E0B);
  static const Color creditCardStart = Color(0xFF0F172A);
  static const Color creditCardEnd = Color(0xFF0369A1);
  static const Color visaCardStart = Color(0xFF0A192F);
  static const Color visaCardEnd = Color(0xFF0077B6);
  static const Color mastercardCardStart = Color(0xFF141416);
  static const Color mastercardCardEnd = Color(0xFF2D2422);
  static const Color meezaPurpleLight = Color(0xFF4A148C);
  static const Color meezaPurpleMid = Color(0xFF2D0A57);
  static const Color meezaPurpleDark = Color(0xFF1A0633);
  static const Color meezaGold = Color(0xFFFFB300);
  static const Color meezaBadgeWhite = Color(0xFFFFFFFF);
  static const Color mastercardRed = Color(0xFFEB001B);
  static const Color mastercardAmber = Color(0xFFF79E1B);
  static const Color mastercardBlend = Color(0xFFFF5F00);

  static const Color lightBgPrimary = Color(0xFFFFFFFF);
  static const Color lightBgSurface = Color(0xFFF8FAFC);
  static const Color lightBorderSubtle = Color(0xFFE2E8F0);
  static const Color lightBrandPrimary = Color(0xFF00ACEF);
  static const Color lightAccentAvailable = Color(0xFF16A34A);
  static const Color lightAccentWarning = Color(0xFFEA580C);
  static const Color lightAccentDanger = Color(0xFFDC2626);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  static const Color darkBgPrimary = Color(0xFF121212);
  static const Color darkBgSurface = Color(0xFF1E1E1E);
  static const Color darkBorderSubtle = Color(0xFF2E2E2E);
  static const Color darkBrandPrimary = Color(0xFF00ACEF);
  static const Color darkAccentAvailable = Color(0xFF8CC63F);
  static const Color darkAccentWarning = Color(0xFFFF6B00);
  static const Color darkAccentDanger = Color(0xFFEF4444);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  static const Color darkSkeletonBase = Color(0xFF1E242B);
  static const Color darkSkeletonHighlight = Color(0xFF2E3742);
  static const Color lightSkeletonBase = Color(0xFFE5E7EB);
  static const Color lightSkeletonHighlight = Color(0xFFF3F4F6);

  static const AppColorPalette lightPalette = AppColorPalette(
    bgPrimary: lightBgPrimary,
    bgSurface: lightBgSurface,
    borderSubtle: lightBorderSubtle,
    brandPrimary: lightBrandPrimary,
    accentAvailable: lightAccentAvailable,
    accentWarning: lightAccentWarning,
    accentDanger: lightAccentDanger,
    textPrimary: lightTextPrimary,
    textSecondary: lightTextSecondary,
  );

  static const AppColorPalette darkPalette = AppColorPalette(
    bgPrimary: darkBgPrimary,
    bgSurface: darkBgSurface,
    borderSubtle: darkBorderSubtle,
    brandPrimary: darkBrandPrimary,
    accentAvailable: darkAccentAvailable,
    accentWarning: darkAccentWarning,
    accentDanger: darkAccentDanger,
    textPrimary: darkTextPrimary,
    textSecondary: darkTextSecondary,
  );

  static AppColorPalette of(BuildContext context) {
    final palette = Theme.of(context).extension<AppColorPalette>();
    if (palette != null) {
      return palette;
    }
    return Theme.of(context).brightness == Brightness.dark
        ? darkPalette
        : lightPalette;
  }
}

@immutable
class AppColorPalette extends ThemeExtension<AppColorPalette> {
  const AppColorPalette({
    required this.bgPrimary,
    required this.bgSurface,
    required this.borderSubtle,
    required this.brandPrimary,
    required this.accentAvailable,
    required this.accentWarning,
    required this.accentDanger,
    required this.textPrimary,
    required this.textSecondary,
  });

  final Color bgPrimary;
  final Color bgSurface;
  final Color borderSubtle;
  final Color brandPrimary;
  final Color accentAvailable;
  final Color accentWarning;
  final Color accentDanger;
  final Color textPrimary;
  final Color textSecondary;

  @override
  AppColorPalette copyWith({
    Color? bgPrimary,
    Color? bgSurface,
    Color? borderSubtle,
    Color? brandPrimary,
    Color? accentAvailable,
    Color? accentWarning,
    Color? accentDanger,
    Color? textPrimary,
    Color? textSecondary,
  }) {
    return AppColorPalette(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSurface: bgSurface ?? this.bgSurface,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      accentAvailable: accentAvailable ?? this.accentAvailable,
      accentWarning: accentWarning ?? this.accentWarning,
      accentDanger: accentDanger ?? this.accentDanger,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
    );
  }

  @override
  AppColorPalette lerp(covariant ThemeExtension<AppColorPalette>? other, double t) {
    if (other is! AppColorPalette) {
      return this;
    }
    return AppColorPalette(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t) ?? bgPrimary,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t) ?? bgSurface,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      brandPrimary:
          Color.lerp(brandPrimary, other.brandPrimary, t) ?? brandPrimary,
      accentAvailable:
          Color.lerp(accentAvailable, other.accentAvailable, t) ??
              accentAvailable,
      accentWarning:
          Color.lerp(accentWarning, other.accentWarning, t) ?? accentWarning,
      accentDanger:
          Color.lerp(accentDanger, other.accentDanger, t) ?? accentDanger,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
    );
  }
}
