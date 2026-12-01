import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:equatable/equatable.dart';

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
  });

  final List<GarageModel> allGarages;
  final List<GarageModel> filteredGarages;
  final String searchQuery;
  final GarageFilter selectedFilter;
  final Set<String> favoriteGarageIds;

  bool isFavorite(String garageId) => favoriteGarageIds.contains(garageId);

  GarageModel? garageById(String id) {
    for (final garage in allGarages) {
      if (garage.id == id) {
        return garage;
      }
    }
    return null;
  }

  HomeState copyWith({
    List<GarageModel>? allGarages,
    List<GarageModel>? filteredGarages,
    String? searchQuery,
    GarageFilter? selectedFilter,
    Set<String>? favoriteGarageIds,
  }) {
    return HomeState(
      allGarages: allGarages ?? this.allGarages,
      filteredGarages: filteredGarages ?? this.filteredGarages,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      favoriteGarageIds: favoriteGarageIds ?? this.favoriteGarageIds,
    );
  }

  @override
  List<Object?> get props => [
        allGarages,
        filteredGarages,
        searchQuery,
        selectedFilter,
        favoriteGarageIds,
      ];
}
