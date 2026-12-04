import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationStatus {
  success,
  outsideSupportedRegion,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

class LocationResult extends Equatable {
  const LocationResult({
    required this.status,
    this.coordinates,
    this.resolvedAreaName,
  });

  final LocationStatus status;
  final LatLng? coordinates;
  final String? resolvedAreaName;

  bool get isSuccess =>
      status == LocationStatus.success && coordinates != null;

  bool get isOutsideSupportedRegion =>
      status == LocationStatus.outsideSupportedRegion;

  @override
  List<Object?> get props => [status, coordinates, resolvedAreaName];
}

class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  static const double _minEgyptLat = 22.0;
  static const double _maxEgyptLat = 32.0;
  static const double _minEgyptLng = 24.0;
  static const double _maxEgyptLng = 37.0;

  static bool isInsideEgypt(double latitude, double longitude) {
    return latitude >= _minEgyptLat &&
        latitude <= _maxEgyptLat &&
        longitude >= _minEgyptLng &&
        longitude <= _maxEgyptLng;
  }

  Future<LocationResult> getCurrentLocation() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return const LocationResult(status: LocationStatus.unavailable);
    }

    try {
      return await _resolveLocation().timeout(const Duration(seconds: 8));
    } catch (_) {
      return const LocationResult(status: LocationStatus.unavailable);
    }
  }

  Future<LocationResult> _resolveLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationResult(status: LocationStatus.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationResult(status: LocationStatus.permissionDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(
        status: LocationStatus.permissionDeniedForever,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 8),
      ),
    );

    final coords = LatLng(position.latitude, position.longitude);

    if (!isInsideEgypt(position.latitude, position.longitude)) {
      return LocationResult(
        status: LocationStatus.outsideSupportedRegion,
        coordinates: coords,
      );
    }

    String? areaLabel;
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        areaLabel = _pickReadableArea(placemarks.first);
      }
    } catch (_) {
      areaLabel = null;
    }

    return LocationResult(
      status: LocationStatus.success,
      coordinates: coords,
      resolvedAreaName: areaLabel,
    );
  }

  double calculateDistanceKm(LatLng from, LatLng to) {
    final meters = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    return double.parse((meters / 1000.0).toStringAsFixed(1));
  }

  String? _pickReadableArea(Placemark place) {
    final candidates = [
      place.subAdministrativeArea,
      place.locality,
      place.administrativeArea,
    ];
    for (final item in candidates) {
      if (item != null && item.trim().isNotEmpty) {
        return item.trim();
      }
    }
    return null;
  }
}
