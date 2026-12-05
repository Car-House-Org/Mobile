import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum GarageFilter {
  nearest,
  available,
  lowestPrice,
  topRated;

  String get label {
    switch (this) {
      case GarageFilter.nearest:
        return 'Nearest';
      case GarageFilter.available:
        return 'Available';
      case GarageFilter.lowestPrice:
        return 'Lowest Price';
      case GarageFilter.topRated:
        return 'Top Rated';
    }
  }
}

class HomeState extends Equatable {
  const HomeState({
    this.allGarages = const [],
    this.filteredGarages = const [],
    this.searchQuery = '',
    this.selectedFilter = GarageFilter.nearest,
    this.favoriteGarageIds = const <String>{},
    this.isMapView = false,
    this.selectedArea = MockGarageRepository.elShoroukArea,
    this.headerLocationLabel = MockGarageRepository.elShoroukArea,
    this.mapCenter = MockGarageRepository.defaultCenter,
    this.mapZoom = 13.8,
    this.mapCameraRevision = 0,
    this.userCoordinates,
    this.isLocating = false,
    this.isLoading = false,
    this.selectedMapGarageId,
    this.locationMessage,
    this.locationMessageId = 0,
  });

  final List<GarageModel> allGarages;
  final List<GarageModel> filteredGarages;
  final String searchQuery;
  final GarageFilter selectedFilter;
  final Set<String> favoriteGarageIds;
  final bool isMapView;
  final String selectedArea;
  final String headerLocationLabel;
  final LatLng mapCenter;
  final double mapZoom;
  final int mapCameraRevision;
  final LatLng? userCoordinates;
  final bool isLocating;
  final bool isLoading;
  final String? selectedMapGarageId;
  final String? locationMessage;
  final int locationMessageId;

  bool isFavorite(String garageId) => favoriteGarageIds.contains(garageId);

  GarageModel? garageById(String id) {
    for (final garage in allGarages) {
      if (garage.id == id) {
        return garage;
      }
    }
    return null;
  }

  GarageModel? get selectedMapGarage {
    if (selectedMapGarageId == null) {
      return null;
    }
    for (final garage in filteredGarages) {
      if (garage.id == selectedMapGarageId) {
        return garage;
      }
    }
    return garageById(selectedMapGarageId!);
  }

  int garageCountForArea(String areaName) {
    if (areaName == MockGarageRepository.allAreas) {
      return allGarages.length;
    }
    return allGarages.where((g) => g.area == areaName).length;
  }

  HomeState copyWith({
    List<GarageModel>? allGarages,
    List<GarageModel>? filteredGarages,
    String? searchQuery,
    GarageFilter? selectedFilter,
    Set<String>? favoriteGarageIds,
    bool? isMapView,
    String? selectedArea,
    String? headerLocationLabel,
    LatLng? mapCenter,
    double? mapZoom,
    int? mapCameraRevision,
    LatLng? userCoordinates,
    bool? isLocating,
    bool? isLoading,
    String? selectedMapGarageId,
    bool clearSelectedMapGarage = false,
    String? locationMessage,
    int? locationMessageId,
  }) {
    return HomeState(
      allGarages: allGarages ?? this.allGarages,
      filteredGarages: filteredGarages ?? this.filteredGarages,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      favoriteGarageIds: favoriteGarageIds ?? this.favoriteGarageIds,
      isMapView: isMapView ?? this.isMapView,
      selectedArea: selectedArea ?? this.selectedArea,
      headerLocationLabel: headerLocationLabel ?? this.headerLocationLabel,
      mapCenter: mapCenter ?? this.mapCenter,
      mapZoom: mapZoom ?? this.mapZoom,
      mapCameraRevision: mapCameraRevision ?? this.mapCameraRevision,
      userCoordinates: userCoordinates ?? this.userCoordinates,
      isLocating: isLocating ?? this.isLocating,
      isLoading: isLoading ?? this.isLoading,
      selectedMapGarageId: clearSelectedMapGarage
          ? null
          : (selectedMapGarageId ?? this.selectedMapGarageId),
      locationMessage: locationMessage ?? this.locationMessage,
      locationMessageId: locationMessageId ?? this.locationMessageId,
    );
  }

  @override
  List<Object?> get props => [
        allGarages,
        filteredGarages,
        searchQuery,
        selectedFilter,
        favoriteGarageIds,
        isMapView,
        selectedArea,
        headerLocationLabel,
        mapCenter,
        mapZoom,
        mapCameraRevision,
        userCoordinates,
        isLocating,
        isLoading,
        selectedMapGarageId,
        locationMessage,
        locationMessageId,
      ];
}
