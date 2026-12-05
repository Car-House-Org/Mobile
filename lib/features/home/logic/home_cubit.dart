import 'dart:async';
import 'dart:math' as math;

import 'package:car_house_app/core/services/location_service.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/home/logic/garage_search_matcher.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    MockGarageRepository? repository,
    LocationService? locationService,
  })  : _repository = repository ?? MockGarageRepository.instance,
        _locationService = locationService ?? LocationService.instance,
        super(const HomeState()) {
    refreshGarages();
    detectCurrentLocation(silent: true);
  }

  final MockGarageRepository _repository;
  final LocationService _locationService;
  Timer? _loadingTimer;
  Completer<void>? _loadingCompleter;
  bool _hasTriggeredInitialHomeLoad = false;

  Future<void> _triggerSkeletonLoad({
    Duration duration = const Duration(milliseconds: 900),
  }) {
    _loadingTimer?.cancel();
    if (_loadingCompleter != null && !_loadingCompleter!.isCompleted) {
      _loadingCompleter!.complete();
    }
    final completer = Completer<void>();
    _loadingCompleter = completer;

    emit(state.copyWith(isLoading: true));
    _loadingTimer = Timer(duration, () {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false));
      }
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  @override
  Future<void> close() {
    _loadingTimer?.cancel();
    if (_loadingCompleter != null && !_loadingCompleter!.isCompleted) {
      _loadingCompleter!.complete();
    }
    return super.close();
  }

  void ensureInitialHomeLoad() {
    if (_hasTriggeredInitialHomeLoad) {
      return;
    }
    _hasTriggeredInitialHomeLoad = true;
    loadGarages();
  }

  Future<void> loadGarages() {
    refreshGarages();
    return _triggerSkeletonLoad();
  }

  void refreshGarages() {
    final rawGarages = _repository.getGarages();
    final userCoords = state.userCoordinates;
    final garages = userCoords == null
        ? rawGarages
        : rawGarages
            .map(
              (g) => g.copyWith(
                distanceKm: _locationService.calculateDistanceKm(
                  userCoords,
                  g.coordinates,
                ),
              ),
            )
            .toList();
    final filtered = _applyPipeline(
      garages: garages,
      selectedArea: state.selectedArea,
      query: state.searchQuery,
      filter: state.selectedFilter,
    );
    final keepSelection = state.selectedMapGarageId != null &&
        filtered.any((g) => g.id == state.selectedMapGarageId);
    emit(
      state.copyWith(
        allGarages: garages,
        filteredGarages: filtered,
        clearSelectedMapGarage: !keepSelection,
      ),
    );
  }

  void toggleMapView() {
    final nextIsMap = !state.isMapView;
    if (nextIsMap &&
        state.searchQuery.trim().isNotEmpty &&
        state.filteredGarages.length == 1) {
      final match = state.filteredGarages.first;
      emit(
        state.copyWith(
          isMapView: true,
          selectedMapGarageId: match.id,
          mapCenter: LatLng(match.latitude - 0.0022, match.longitude),
          mapZoom: math.max(state.mapZoom, 15.0),
          mapCameraRevision: state.mapCameraRevision + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        isMapView: nextIsMap,
        clearSelectedMapGarage: !nextIsMap,
      ),
    );
  }

  void selectMapGarage(String? garageId) {
    if (garageId == null) {
      emit(state.copyWith(clearSelectedMapGarage: true));
      return;
    }

    final garage = state.garageById(garageId);
    if (garage == null) {
      return;
    }

    final offsetCenter = LatLng(garage.latitude - 0.0022, garage.longitude);
    emit(
      state.copyWith(
        selectedMapGarageId: garageId,
        mapCenter: offsetCenter,
        mapZoom: state.mapZoom < 14.0 ? 14.5 : state.mapZoom,
        mapCameraRevision: state.mapCameraRevision + 1,
      ),
    );
  }

  void openGarageOnMap(GarageModel garage) {
    final targetArea = state.selectedArea == MockGarageRepository.allAreas ||
            state.selectedArea == garage.area
        ? state.selectedArea
        : garage.area;
    final filtered = _applyPipeline(
      garages: state.allGarages,
      selectedArea: targetArea,
      query: '',
      filter: GarageFilter.nearest,
    );

    emit(
      state.copyWith(
        isMapView: true,
        selectedArea: targetArea,
        headerLocationLabel: targetArea,
        searchQuery: '',
        selectedFilter: GarageFilter.nearest,
        filteredGarages: filtered,
        selectedMapGarageId: garage.id,
        mapCenter: LatLng(garage.latitude - 0.002, garage.longitude),
        mapZoom: 15.2,
        mapCameraRevision: state.mapCameraRevision + 1,
      ),
    );
  }

  void selectArea(String areaName) {
    final areaInfo = _repository.getSupportedArea(areaName);
    final zoom = areaInfo.isAllAreas ? 11.3 : 13.8;
    final filtered = _applyPipeline(
      garages: state.allGarages,
      selectedArea: areaInfo.name,
      query: state.searchQuery,
      filter: state.selectedFilter,
    );

    emit(
      state.copyWith(
        selectedArea: areaInfo.name,
        headerLocationLabel: areaInfo.name,
        mapCenter: areaInfo.center,
        mapZoom: zoom,
        mapCameraRevision: state.mapCameraRevision + 1,
        clearSelectedMapGarage: true,
        filteredGarages: filtered,
      ),
    );
    _triggerSkeletonLoad();
  }

  Future<void> recenterMap() async {
    final userCoords = state.userCoordinates;
    if (userCoords != null) {
      emit(
        state.copyWith(
          mapCenter: userCoords,
          mapZoom: 14.2,
          mapCameraRevision: state.mapCameraRevision + 1,
        ),
      );
      return;
    }
    await detectCurrentLocation(silent: false);
  }

  Future<void> detectCurrentLocation({bool silent = false}) async {
    if (isClosed) {
      return;
    }
    emit(state.copyWith(isLocating: true));

    final result = await _locationService.getCurrentLocation();
    if (isClosed) {
      return;
    }

    if (result.isSuccess && result.coordinates != null) {
      final userCoords = result.coordinates!;
      final updatedGarages = state.allGarages
          .map(
            (g) => g.copyWith(
              distanceKm: _locationService.calculateDistanceKm(
                userCoords,
                g.coordinates,
              ),
            ),
          )
          .toList();

      SupportedArea closestArea = MockGarageRepository.supportedAreas.first;
      var minAreaDist = double.infinity;
      for (final area in MockGarageRepository.supportedAreas) {
        if (area.isAllAreas) {
          continue;
        }
        final dist = _locationService.calculateDistanceKm(
          userCoords,
          area.center,
        );
        if (dist < minAreaDist) {
          minAreaDist = dist;
          closestArea = area;
        }
      }

      final targetArea = minAreaDist <= 15.0
          ? closestArea.name
          : MockGarageRepository.allAreas;
      final displayLabel = result.resolvedAreaName ?? closestArea.name;
      final filtered = _applyPipeline(
        garages: updatedGarages,
        selectedArea: targetArea,
        query: state.searchQuery,
        filter: state.selectedFilter,
      );

      emit(
        state.copyWith(
          isLocating: false,
          userCoordinates: userCoords,
          allGarages: updatedGarages,
          filteredGarages: filtered,
          selectedArea: targetArea,
          headerLocationLabel: displayLabel,
          mapCenter: userCoords,
          mapZoom: minAreaDist <= 15.0 ? 13.8 : 11.8,
          mapCameraRevision: state.mapCameraRevision + 1,
          clearSelectedMapGarage: true,
          locationMessage: silent ? null : 'Location set to $displayLabel',
          locationMessageId:
              silent ? state.locationMessageId : state.locationMessageId + 1,
        ),
      );
      return;
    }

    final fallbackArea = _repository.getSupportedArea(
      MockGarageRepository.elShoroukArea,
    );
    final fallbackFiltered = _applyPipeline(
      garages: state.allGarages,
      selectedArea: fallbackArea.name,
      query: state.searchQuery,
      filter: state.selectedFilter,
    );

    String? feedback;
    if (result.isOutsideSupportedRegion) {
      feedback =
          'Detected location is outside Egypt — showing El Shorouk City garages.';
    } else if (!silent) {
      switch (result.status) {
        case LocationStatus.serviceDisabled:
          feedback =
              'Location services are disabled — showing El Shorouk City.';
        case LocationStatus.permissionDenied:
        case LocationStatus.permissionDeniedForever:
          feedback =
              'Location permission denied — showing El Shorouk City.';
        case LocationStatus.unavailable:
        case LocationStatus.outsideSupportedRegion:
        case LocationStatus.success:
          feedback = 'Unable to detect GPS location — showing El Shorouk City.';
      }
    }

    emit(
      state.copyWith(
        isLocating: false,
        selectedArea: fallbackArea.name,
        headerLocationLabel: fallbackArea.name,
        mapCenter: fallbackArea.center,
        mapZoom: 13.8,
        mapCameraRevision:
            silent ? state.mapCameraRevision : state.mapCameraRevision + 1,
        filteredGarages: fallbackFiltered,
        locationMessage: feedback,
        locationMessageId: feedback != null
            ? state.locationMessageId + 1
            : state.locationMessageId,
      ),
    );
  }

  void updateSearchQuery(String query) {
    final trimmed = query.trim();
    final filtered = _applyPipeline(
      garages: state.allGarages,
      selectedArea: state.selectedArea,
      query: query,
      filter: state.selectedFilter,
    );
    if (state.isMapView && trimmed.isNotEmpty && filtered.length == 1) {
      final match = filtered.first;
      emit(
        state.copyWith(
          searchQuery: query,
          filteredGarages: filtered,
          selectedMapGarageId: match.id,
          mapCenter: LatLng(match.latitude - 0.0022, match.longitude),
          mapZoom: 15.0,
          mapCameraRevision: state.mapCameraRevision + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        searchQuery: query,
        filteredGarages: filtered,
        clearSelectedMapGarage: true,
      ),
    );
  }

  void submitSearchOnMap() {
    if (!state.isMapView ||
        state.searchQuery.trim().isEmpty ||
        state.filteredGarages.isEmpty) {
      return;
    }
    final topMatch = state.filteredGarages.first;
    emit(
      state.copyWith(
        selectedMapGarageId: topMatch.id,
        mapCenter: LatLng(topMatch.latitude - 0.0022, topMatch.longitude),
        mapZoom: math.max(state.mapZoom, 15.0),
        mapCameraRevision: state.mapCameraRevision + 1,
      ),
    );
  }

  void clearSearch() {
    updateSearchQuery('');
  }

  void selectFilter(GarageFilter filter) {
    if (filter == state.selectedFilter) {
      return;
    }
    final filtered = _applyPipeline(
      garages: state.allGarages,
      selectedArea: state.selectedArea,
      query: state.searchQuery,
      filter: filter,
    );
    emit(
      state.copyWith(
        selectedFilter: filter,
        filteredGarages: filtered,
        clearSelectedMapGarage: true,
      ),
    );
  }

  void toggleFavorite(String garageId) {
    final updated = Set<String>.from(state.favoriteGarageIds);
    if (updated.contains(garageId)) {
      updated.remove(garageId);
    } else {
      updated.add(garageId);
    }
    emit(state.copyWith(favoriteGarageIds: updated));
  }

  void clearFavorites() {
    if (state.favoriteGarageIds.isEmpty) {
      return;
    }
    emit(state.copyWith(favoriteGarageIds: const <String>{}));
  }

  static List<GarageModel> _applyPipeline({
    required List<GarageModel> garages,
    required String selectedArea,
    required String query,
    required GarageFilter filter,
  }) {
    final trimmedQuery = query.trim();
    final includeAreaInSearch = selectedArea == MockGarageRepository.allAreas;
    final scores = <String, int>{};

    final result = garages.where((garage) {
      final matchesArea = selectedArea == MockGarageRepository.allAreas ||
          garage.area == selectedArea;
      if (!matchesArea) {
        return false;
      }

      if (filter == GarageFilter.available && garage.availableSpots <= 0) {
        return false;
      }

      if (trimmedQuery.isNotEmpty) {
        final score = GarageSearchMatcher.scoreGarageMatch(
          garage,
          trimmedQuery,
          includeArea: includeAreaInSearch,
        );
        if (score <= 0) {
          return false;
        }
        scores[garage.id] = score;
      }

      return true;
    }).toList();

    int compareByFilter(GarageModel a, GarageModel b) {
      switch (filter) {
        case GarageFilter.nearest:
        case GarageFilter.available:
          return a.distanceKm.compareTo(b.distanceKm);
        case GarageFilter.lowestPrice:
          return a.pricePerHour.compareTo(b.pricePerHour);
        case GarageFilter.topRated:
          return b.rating.compareTo(a.rating);
      }
    }

    if (trimmedQuery.isNotEmpty) {
      result.sort((a, b) {
        final scoreCompare = (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0);
        if (scoreCompare != 0) {
          return scoreCompare;
        }
        return compareByFilter(a, b);
      });
    } else {
      result.sort(compareByFilter);
    }

    return result;
  }
}
