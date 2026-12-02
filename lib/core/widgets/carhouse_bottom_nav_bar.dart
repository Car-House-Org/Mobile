import 'dart:math' as math;

import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

export 'package:car_house_app/core/models/ticket_status.dart';

class CarHouseBottomNavBar extends StatelessWidget {
  const CarHouseBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.ticketStatus = TicketStatus.none,
    this.onTicketTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final TicketStatus ticketStatus;
  final VoidCallback? onTicketTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barHeight = 68.h;
    final buttonSize = 56.w;
    final buttonRadius = buttonSize / 2;
    final notchGap = 7.w;
    final cornerRadius = 28.r;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
        child: SizedBox(
          height: barHeight + buttonRadius,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: barHeight,
                child: CustomPaint(
                  painter: _NotchedNavBarPainter(
                    fillColor: palette.bgSurface,
                    borderColor: palette.borderSubtle,
                    shadowColor: AppColors.shadow.withValues(
                      alpha: isDark ? 0.45 : 0.08,
                    ),
                    cornerRadius: cornerRadius,
                    notchRadius: buttonRadius + notchGap,
                    shoulderFilletRadius: 12.w,
                    borderWidth: 1.w,
                    shadowBlur: 14.r,
                    shadowOffsetY: 6.h,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: _NavBarItem(
                            label: 'Home',
                            icon: IconsaxPlusLinear.home_2,
                            selectedIcon: IconsaxPlusBold.home_2,
                            isSelected: currentIndex == 0,
                            onTap: () => onTap(0),
                          ),
                        ),
                        Expanded(
                          child: _NavBarItem(
                            label: 'Bookings',
                            icon: IconsaxPlusLinear.calendar_tick,
                            selectedIcon: IconsaxPlusBold.calendar_tick,
                            isSelected: currentIndex == 1,
                            onTap: () => onTap(1),
                          ),
                        ),
                        SizedBox(width: 80.w),
                        Expanded(
                          child: _NavBarItem(
                            label: 'Vehicles',
                            icon: IconsaxPlusLinear.car,
                            selectedIcon: IconsaxPlusBold.car,
                            isSelected: currentIndex == 2,
                            onTap: () => onTap(2),
                          ),
                        ),
                        Expanded(
                          child: _NavBarItem(
                            label: 'Profile',
                            icon: IconsaxPlusLinear.user,
                            selectedIcon: IconsaxPlusBold.user,
                            isSelected: currentIndex == 3,
                            onTap: () => onTap(3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: _CenterTicketButton(
                  size: buttonSize,
                  ticketStatus: ticketStatus,
                  onTap: onTicketTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotchedNavBarPainter extends CustomPainter {
  const _NotchedNavBarPainter({
    required this.fillColor,
    required this.borderColor,
    required this.shadowColor,
    required this.cornerRadius,
    required this.notchRadius,
    required this.shoulderFilletRadius,
    required this.borderWidth,
    required this.shadowBlur,
    required this.shadowOffsetY,
  });

  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;
  final double cornerRadius;
  final double notchRadius;
  final double shoulderFilletRadius;
  final double borderWidth;
  final double shadowBlur;
  final double shadowOffsetY;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final radius = math.min(cornerRadius, height / 2);
    final centerX = width / 2;

    final alpha = math.asin(
      (shoulderFilletRadius / (notchRadius + shoulderFilletRadius)).clamp(
        0.0,
        0.99,
      ),
    );
    final cosAlpha = math.cos(alpha);
    final sinAlpha = math.sin(alpha);
    final dxFillet = (notchRadius + shoulderFilletRadius) * cosAlpha;

    final sweepAngle = (math.pi / 2) - alpha;
    final bezierFactor = (4 / 3) * math.tan(sweepAngle / 4);
    final filletHandle = shoulderFilletRadius * bezierFactor;
    final notchHandle = notchRadius * bezierFactor;

    final p0 = Offset(centerX - dxFillet, 0);
    final p1 = Offset(
      centerX - notchRadius * cosAlpha,
      notchRadius * sinAlpha,
    );
    final p2 = Offset(centerX, notchRadius);
    final p3 = Offset(
      centerX + notchRadius * cosAlpha,
      notchRadius * sinAlpha,
    );
    final p4 = Offset(centerX + dxFillet, 0);

    final path = Path()
      ..moveTo(radius, 0)
      ..lineTo(p0.dx, p0.dy)
      ..cubicTo(
        p0.dx + filletHandle,
        p0.dy,
        p1.dx - filletHandle * sinAlpha,
        p1.dy - filletHandle * cosAlpha,
        p1.dx,
        p1.dy,
      )
      ..cubicTo(
        p1.dx + notchHandle * sinAlpha,
        p1.dy + notchHandle * cosAlpha,
        p2.dx - notchHandle,
        p2.dy,
        p2.dx,
        p2.dy,
      )
      ..cubicTo(
        p2.dx + notchHandle,
        p2.dy,
        p3.dx - notchHandle * sinAlpha,
        p3.dy + notchHandle * cosAlpha,
        p3.dx,
        p3.dy,
      )
      ..cubicTo(
        p3.dx + filletHandle * sinAlpha,
        p3.dy - filletHandle * cosAlpha,
        p4.dx - filletHandle,
        p4.dy,
        p4.dx,
        p4.dy,
      )
      ..lineTo(width - radius, 0)
      ..arcToPoint(
        Offset(width, radius),
        radius: Radius.circular(radius),
      )
      ..lineTo(width, height - radius)
      ..arcToPoint(
        Offset(width - radius, height),
        radius: Radius.circular(radius),
      )
      ..lineTo(radius, height)
      ..arcToPoint(
        Offset(0, height - radius),
        radius: Radius.circular(radius),
      )
      ..lineTo(0, radius)
      ..arcToPoint(
        Offset(radius, 0),
        radius: Radius.circular(radius),
      )
      ..close();

    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur);
    canvas.drawPath(path.shift(Offset(0, shadowOffsetY)), shadowPaint);

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _NotchedNavBarPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.notchRadius != notchRadius ||
        oldDelegate.shoulderFilletRadius != shoulderFilletRadius ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.shadowBlur != shadowBlur ||
        oldDelegate.shadowOffsetY != shadowOffsetY;
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final itemColor = isSelected ? palette.brandPrimary : palette.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? selectedIcon : icon,
            size: 22.r,
            color: itemColor,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: itemColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterTicketButton extends StatelessWidget {
  const _CenterTicketButton({
    required this.size,
    required this.ticketStatus,
    this.onTap,
  });

  final double size;
  final TicketStatus ticketStatus;
  final VoidCallback? onTap;

  Color _resolveStatusColor(AppColorPalette palette) {
    switch (ticketStatus) {
      case TicketStatus.none:
        return palette.textSecondary;
      case TicketStatus.confirmed:
        return palette.accentWarning;
      case TicketStatus.active:
        return palette.accentAvailable;
      case TicketStatus.error:
        return palette.accentDanger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final statusColor = _resolveStatusColor(palette);
    final ringColor = Theme.of(context).scaffoldBackgroundColor;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.brandPrimary,
              boxShadow: [
                BoxShadow(
                  color: palette.brandPrimary.withValues(alpha: 0.35),
                  blurRadius: 18.r,
                  spreadRadius: 1.r,
                ),
              ],
            ),
            child: Material(
              color: AppColors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onTap ?? () {},
                customBorder: const CircleBorder(),
                child: Center(
                  child: Icon(
                    IconsaxPlusLinear.ticket,
                    size: 26.sp,
                    color: AppColors.onBrandPrimary,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 1.h,
            right: 1.w,
            child: IgnorePointer(
              child: Container(
                width: 13.w,
                height: 13.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                  border: Border.all(
                    color: ringColor,
                    width: 2.5.w,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
