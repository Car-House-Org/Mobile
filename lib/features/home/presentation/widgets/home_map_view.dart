import 'dart:math' as math;

import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/logic/home_cubit.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:car_house_app/features/home/presentation/widgets/carhouse_tile_layer.dart';
import 'package:car_house_app/features/home/presentation/widgets/map_garage_preview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:latlong2/latlong.dart' show LatLng;

class HomeMapView extends StatefulWidget {
  const HomeMapView({
    super.key,
    required this.onOpenDetails,
    required this.onBookGarage,
  });

  final ValueChanged<GarageModel> onOpenDetails;
  final ValueChanged<GarageModel> onBookGarage;

  @override
  State<HomeMapView> createState() => _HomeMapViewState();
}

class _HomeMapViewState extends State<HomeMapView> {
  final MapController _mapController = MapController();

  void _safeMoveCamera(LatLng center, double zoom) {
    try {
      _mapController.move(center, zoom);
    } catch (_) {}
  }

  void _safeFitGarages(List<GarageModel> garages) {
    if (garages.isEmpty) {
      return;
    }
    if (garages.length == 1) {
      final match = garages.first;
      _safeMoveCamera(
        LatLng(match.latitude - 0.0022, match.longitude),
        15.0,
      );
      return;
    }
    final points = garages.map((g) => g.coordinates).toList();
    final bounds = LatLngBounds.fromPoints(points);
    if (bounds.north == bounds.south && bounds.east == bounds.west) {
      _safeMoveCamera(points.first, 15.0);
      return;
    }
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: EdgeInsets.fromLTRB(44.w, 220.h, 44.w, 150.h),
          maxZoom: 15.5,
        ),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBarTop = math.max(
      MediaQuery.of(context).padding.bottom,
      68.h + 28.w + 12.h + MediaQuery.of(context).viewPadding.bottom,
    );
    final previewCardBottom = navBarTop + 12.h;
    final previewCardHeight = 82.w + 24.w + 2;

    return BlocConsumer<HomeCubit, HomeState>(
      listenWhen: (previous, current) =>
          previous.mapCameraRevision != current.mapCameraRevision ||
          previous.searchQuery != current.searchQuery ||
          (previous.isMapView != current.isMapView && current.isMapView),
      listener: (context, state) {
        if (state.selectedMapGarageId != null) {
          _safeMoveCamera(state.mapCenter, state.mapZoom);
        } else if (state.isMapView && state.searchQuery.trim().isNotEmpty) {
          _safeFitGarages(state.filteredGarages);
        } else {
          _safeMoveCamera(state.mapCenter, state.mapZoom);
        }
      },
      builder: (context, state) {
        final selectedGarage = state.selectedMapGarage;
        final myLocationBottom = selectedGarage == null
            ? navBarTop + 16.h
            : previewCardBottom + previewCardHeight + 12.h;

        final markers = <Marker>[
          if (state.userCoordinates != null)
            Marker(
              key: const ValueKey<String>('user_location_marker'),
              point: state.userCoordinates!,
              width: 38.w,
              height: 38.w,
              child: const _UserLocationDot(),
            ),
          ...state.filteredGarages.map((garage) {
            final isSelected = garage.id == state.selectedMapGarageId;
            return Marker(
              key: ValueKey<String>('garage_pin_${garage.id}_$isSelected'),
              point: garage.coordinates,
              width: 96.w,
              height: 46.h,
              alignment: Alignment.topCenter,
              child: _GaragePricePin(
                garage: garage,
                isSelected: isSelected,
                onTap: () =>
                    context.read<HomeCubit>().selectMapGarage(garage.id),
              ),
            );
          }),
        ];

        final layerKey = ValueKey<String>(
          '${state.filteredGarages.map((g) => g.id).join("_")}_${state.selectedMapGarageId ?? ""}',
        );

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: state.mapCenter,
                initialZoom: state.mapZoom,
                minZoom: 6.0,
                maxZoom: 18.0,
                cameraConstraint: CameraConstraint.contain(
                  bounds: LatLngBounds(
                    const LatLng(21.5, 24.5),
                    const LatLng(32.0, 37.0),
                  ),
                ),
                onTap: (tapPosition, point) =>
                    context.read<HomeCubit>().selectMapGarage(null),
              ),
              children: [
                const CarHouseTileLayer(),
                MarkerLayer(key: layerKey, markers: markers),
              ],
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              right: 16.w,
              bottom: myLocationBottom,
              child: _RecenterLocationButton(
                isLocating: state.isLocating,
                onTap: () => context.read<HomeCubit>().recenterMap(),
                palette: palette,
                isDark: isDark,
              ),
            ),
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom: previewCardBottom,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0, 0.2),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: selectedGarage != null
                    ? MapGaragePreviewCard(
                        key: ValueKey<String>('preview_${selectedGarage.id}'),
                        garage: selectedGarage,
                        onCardTap: () => widget.onOpenDetails(selectedGarage),
                        onBookTap: () => widget.onBookGarage(selectedGarage),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot();

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.brandPrimary.withValues(alpha: 0.22),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 16.w,
        height: 16.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.brandPrimary,
          border: Border.all(
            color: AppColors.onBrandPrimary,
            width: 2.5.w,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.brandPrimary.withValues(alpha: 0.45),
              blurRadius: 8.r,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecenterLocationButton extends StatelessWidget {
  const _RecenterLocationButton({
    required this.isLocating,
    required this.onTap,
    required this.palette,
    required this.isDark,
  });

  final bool isLocating;
  final VoidCallback onTap;
  final AppColorPalette palette;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.w,
      height: 44.w,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: palette.borderSubtle, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: isDark ? 0.45 : 0.1),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Center(
            child: isLocating
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.brandPrimary,
                    ),
                  )
                : Icon(
                    IconsaxPlusBold.gps,
                    size: 20.r,
                    color: palette.brandPrimary,
                  ),
          ),
        ),
      ),
    );
  }
}

class _GaragePricePin extends StatelessWidget {
  const _GaragePricePin({
    required this.garage,
    required this.isSelected,
    required this.onTap,
  });

  final GarageModel garage;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isFull = garage.isFull;

    final Color fillColor;
    final Color borderColor;
    final Color textColor;

    if (isSelected) {
      fillColor = palette.brandPrimary;
      borderColor = palette.brandPrimary;
      textColor = AppColors.onBrandPrimary;
    } else if (isFull) {
      fillColor = palette.bgSurface;
      borderColor = palette.accentDanger.withValues(alpha: 0.45);
      textColor = palette.accentDanger;
    } else {
      fillColor = palette.bgSurface;
      borderColor = palette.borderSubtle;
      textColor = palette.brandPrimary;
    }

    final label = isFull ? 'Full' : '${garage.pricePerHour} EGP';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: isSelected ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(100.r),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: palette.brandPrimary.withValues(alpha: 0.5),
                      blurRadius: 14.r,
                      spreadRadius: 1.r,
                    )
                  else
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.25),
                      blurRadius: 6.r,
                      offset: Offset(0, 2.h),
                    ),
                ],
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            CustomPaint(
              size: Size(10.w, 6.h),
              painter: _PinPointerPainter(color: fillColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinPointerPainter extends CustomPainter {
  const _PinPointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinPointerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
