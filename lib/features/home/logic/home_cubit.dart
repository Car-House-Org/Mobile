import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/home/logic/home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({MockGarageRepository? repository})
      : _repository = repository ?? MockGarageRepository.instance,
        super(const HomeState()) {
    loadGarages();
  }

  final MockGarageRepository _repository;

  void loadGarages() {
    final garages = _repository.getGarages();
    final filtered = _applyQueryAndFilter(
      garages: garages,
      query: state.searchQuery,
      filter: state.selectedFilter,
    );
    emit(state.copyWith(allGarages: garages, filteredGarages: filtered));
  }

  void updateSearchQuery(String query) {
    final filtered = _applyQueryAndFilter(
      garages: state.allGarages,
      query: query,
      filter: state.selectedFilter,
    );
    emit(state.copyWith(searchQuery: query, filteredGarages: filtered));
  }

  void clearSearch() {
    updateSearchQuery('');
  }

  void selectFilter(GarageFilter filter) {
    if (filter == state.selectedFilter) {
      return;
    }
    final filtered = _applyQueryAndFilter(
      garages: state.allGarages,
      query: state.searchQuery,
      filter: filter,
    );
    emit(state.copyWith(selectedFilter: filter, filteredGarages: filtered));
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

  static List<GarageModel> _applyQueryAndFilter({
    required List<GarageModel> garages,
    required String query,
    required GarageFilter filter,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    final result = garages.where((garage) {
      final matchesQuery = normalizedQuery.isEmpty ||
          garage.name.toLowerCase().contains(normalizedQuery) ||
          garage.city.toLowerCase().contains(normalizedQuery);
      if (!matchesQuery) {
        return false;
      }
      if (filter == GarageFilter.available) {
        return garage.availableSpots > 0;
      }
      return true;
    }).toList();

    switch (filter) {
      case GarageFilter.nearest:
      case GarageFilter.available:
        result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case GarageFilter.lowestPrice:
        result.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour));
      case GarageFilter.topRated:
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return result;
  }
}
