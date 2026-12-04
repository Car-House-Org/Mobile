import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SwipeableVehicleCard extends StatelessWidget {
  const SwipeableVehicleCard({
    super.key,
    required this.vehicleKey,
    required this.child,
    required this.onEdit,
    required this.onDelete,
  });

  final String vehicleKey;
  final Widget child;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  Widget _buildActionBackground(
    BuildContext context, {
    required bool isDelete,
  }) {
    final palette = AppColors.of(context);

    return Container(
      color: AppColors.transparent,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      alignment: isDelete ? Alignment.centerLeft : Alignment.centerRight,
      child: Icon(
        isDelete ? IconsaxPlusLinear.trash : IconsaxPlusLinear.edit_2,
        size: 26.sp,
        color: isDelete ? palette.accentDanger : palette.brandPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppSpacing.cardBorderRadius,
      child: Dismissible(
        key: ValueKey<String>('swipe_$vehicleKey'),
        direction: DismissDirection.horizontal,
        dismissThresholds: const {
          DismissDirection.startToEnd: 0.35,
          DismissDirection.endToStart: 0.35,
        },
        background: _buildActionBackground(context, isDelete: true),
        secondaryBackground: _buildActionBackground(context, isDelete: false),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.endToStart) {
            onEdit();
            return false;
          }
          if (direction == DismissDirection.startToEnd) {
            await onDelete();
            return false;
          }
          return false;
        },
        child: child,
      ),
    );
  }
}
