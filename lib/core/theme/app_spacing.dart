import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSpacing {
  AppSpacing._();

  static double get screenHorizontalPadding => 20.w;
  static double get horizontalScreenPadding => screenHorizontalPadding;
  static double get standardGap => 16.h;
  static double get smallGap => 8.h;
  static double get largeGap => 24.h;
  static double get extraLargeGap => 32.h;
  static double get horizontalStandardGap => 16.w;
  static double get horizontalSmallGap => 8.w;

  static double get cardRadius => 16.r;
  static double get buttonRadius => 12.r;

  static EdgeInsets get screenPadding =>
      EdgeInsets.symmetric(horizontal: horizontalScreenPadding);
  static EdgeInsets get cardPadding => EdgeInsets.all(16.r);
  static BorderRadius get cardBorderRadius => BorderRadius.circular(cardRadius);
  static BorderRadius get buttonBorderRadius =>
      BorderRadius.circular(buttonRadius);
}
