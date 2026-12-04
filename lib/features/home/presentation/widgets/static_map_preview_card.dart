import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/home/presentation/widgets/carhouse_tile_layer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart';

class StaticMapPreviewCard extends StatelessWidget {
  const StaticMapPreviewCard({
    super.key,
    required this.coordinates,
    required this.onOpenMapTap,
  });

  final LatLng coordinates;
  final VoidCallback onOpenMapTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: coordinates,
                initialZoom: 15.5,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                const CarHouseTileLayer(),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: coordinates,
                      width: 44.w,
                      height: 44.w,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.accentDanger.withValues(alpha: 0.2),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          IconsaxPlusBold.location,
                          size: 28.r,
                          color: palette.accentDanger,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 10.w,
              bottom: 10.h,
              child: Material(
                color: isDark ? palette.bgPrimary : palette.bgSurface,
                borderRadius: BorderRadius.circular(100.r),
                child: InkWell(
                  onTap: onOpenMapTap,
                  borderRadius: BorderRadius.circular(100.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100.r),
                      border: Border.all(color: palette.borderSubtle, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          IconsaxPlusBold.send_2,
                          size: 14.r,
                          color: palette.brandPrimary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Open in Map',
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.brandPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
