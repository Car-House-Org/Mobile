import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({
    super.key,
    this.sectionTitle,
    required this.tiles,
  });

  final String? sectionTitle;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sectionTitle != null) ...[
          Padding(
            padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
            child: Text(
              sectionTitle!,
              style: textTheme.labelMedium?.copyWith(
                color: palette.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        Container(
          decoration: BoxDecoration(
            color: palette.bgSurface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(tiles.length * 2 - 1, (index) {
              if (index.isOdd) {
                return Padding(
                  padding: EdgeInsets.only(left: 52.w),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: palette.borderSubtle,
                  ),
                );
              }
              return tiles[index ~/ 2];
            }),
          ),
        ),
      ],
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailingValue,
    this.showChevron = false,
    this.trailingWidget,
    this.isDestructive = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailingValue;
  final bool showChevron;
  final Widget? trailingWidget;
  final bool isDestructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final accentColor =
        isDestructive ? palette.accentDanger : palette.brandPrimary;
    final titleColor =
        isDestructive ? palette.accentDanger : palette.textPrimary;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 18.r,
                    color: accentColor,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailingValue != null) ...[
                SizedBox(width: 12.w),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 140.w),
                  child: Text(
                    trailingValue!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              if (trailingWidget != null) ...[
                SizedBox(width: 8.w),
                trailingWidget!,
              ],
              if (showChevron) ...[
                SizedBox(width: 8.w),
                Icon(
                  IconsaxPlusLinear.arrow_right_3,
                  size: 16.r,
                  color: palette.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
