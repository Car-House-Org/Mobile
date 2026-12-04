import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/models/review_model.dart';
import 'package:latlong2/latlong.dart';

class MockGarageRepository {
  MockGarageRepository._() {
    _seedGarages();
  }

  static final MockGarageRepository instance = MockGarageRepository._();

  static const String elShoroukArea = 'El Shorouk City';
  static const String nasrCityArea = 'Nasr City';
  static const String newCairoArea = 'New Cairo';
  static const String allAreas = 'All Areas';

  static const LatLng defaultCenter = LatLng(30.1219, 31.6060);

  static const List<SupportedArea> supportedAreas = [
    SupportedArea(
      name: elShoroukArea,
      center: LatLng(30.1219, 31.6060),
    ),
    SupportedArea(
      name: nasrCityArea,
      center: LatLng(30.0561, 31.3301),
    ),
    SupportedArea(
      name: newCairoArea,
      center: LatLng(30.0074, 31.4913),
    ),
    SupportedArea(
      name: allAreas,
      center: LatLng(30.0620, 31.4760),
      isAllAreas: true,
    ),
  ];

  static const List<String> _standardFacilities = [
    'Covered',
    '24/7 CCTV',
    'Smart Gate',
  ];

  static final List<GarageModel> _initialGarages = [
    const GarageModel(
      id: 'garage_1',
      name: 'El Shorouk Garage',
      city: elShoroukArea,
      area: elShoroukArea,
      latitude: 30.1235,
      longitude: 31.6078,
      distanceKm: 1.5,
      availableSpots: 14,
      totalSpots: 60,
      pricePerHour: 25,
      rating: 4.8,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g1_f0',
          name: 'Ground Floor',
          availableSpots: 0,
          totalSpots: 20,
        ),
        FloorModel(
          id: 'g1_f1',
          name: 'Floor 1',
          availableSpots: 6,
          totalSpots: 20,
        ),
        FloorModel(
          id: 'g1_f2',
          name: 'Floor 2',
          availableSpots: 8,
          totalSpots: 20,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_1_1',
          reviewerName: 'Ahmed Tarek',
          rating: 5,
          comment:
              'Instant plate recognition at the gate and wide covered lanes on every floor.',
        ),
        ReviewModel(
          id: 'rev_1_2',
          reviewerName: 'Nourhan Adel',
          rating: 4.5,
          comment:
              'Very clean garage with clear floor guidance and reliable security cameras.',
        ),
        ReviewModel(
          id: 'rev_1_3',
          reviewerName: 'Karim Mostafa',
          rating: 5,
          comment:
              'Saved me 15 minutes during rush hour. QR backup pass worked immediately.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_2',
      name: 'Sky Plaza Parking',
      city: elShoroukArea,
      area: elShoroukArea,
      latitude: 30.1186,
      longitude: 31.6012,
      distanceKm: 1.9,
      availableSpots: 8,
      totalSpots: 45,
      pricePerHour: 20,
      rating: 4.6,
      imagePath:
          'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g2_b1',
          name: 'Basement 1',
          availableSpots: 0,
          totalSpots: 15,
        ),
        FloorModel(
          id: 'g2_b2',
          name: 'Basement 2',
          availableSpots: 3,
          totalSpots: 15,
        ),
        FloorModel(
          id: 'g2_b3',
          name: 'Basement 3',
          availableSpots: 5,
          totalSpots: 15,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_2_1',
          reviewerName: 'Youssef Hassan',
          rating: 4.5,
          comment:
              'Right underneath Sky Plaza cafés. Smooth entry and fair hourly pricing.',
        ),
        ReviewModel(
          id: 'rev_2_2',
          reviewerName: 'Salma Hesham',
          rating: 4.7,
          comment:
              'Well-lit underground levels and friendly staff on site 24/7.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_3',
      name: 'Panorama Mall Garage',
      city: elShoroukArea,
      area: elShoroukArea,
      latitude: 30.1282,
      longitude: 31.6145,
      distanceKm: 2.7,
      availableSpots: 0,
      totalSpots: 80,
      pricePerHour: 30,
      rating: 4.9,
      imagePath:
          'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g3_f0',
          name: 'Ground Floor',
          availableSpots: 0,
          totalSpots: 25,
        ),
        FloorModel(
          id: 'g3_f1',
          name: 'Floor 1',
          availableSpots: 0,
          totalSpots: 30,
        ),
        FloorModel(
          id: 'g3_f2',
          name: 'Floor 2',
          availableSpots: 0,
          totalSpots: 25,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_3_1',
          reviewerName: 'Mohsen Amr',
          rating: 5,
          comment:
              'Great mall location with smart entry, though it fills up fast on weekends.',
        ),
        ReviewModel(
          id: 'rev_3_2',
          reviewerName: 'Mariam Khaled',
          rating: 4.8,
          comment:
              'Direct elevator access into Panorama Mall and spotless parking floors.',
        ),
        ReviewModel(
          id: 'rev_3_3',
          reviewerName: 'Omar Farouk',
          rating: 5,
          comment: 'Best smart gate setup in El Shorouk. Zero waiting at exit.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_4',
      name: 'City Center Parking',
      city: elShoroukArea,
      area: elShoroukArea,
      latitude: 30.1142,
      longitude: 31.6128,
      distanceKm: 3.5,
      availableSpots: 19,
      totalSpots: 50,
      pricePerHour: 15,
      rating: 4.4,
      imagePath:
          'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g4_f0',
          name: 'Ground Floor',
          availableSpots: 7,
          totalSpots: 25,
        ),
        FloorModel(
          id: 'g4_f1',
          name: 'Floor 1',
          availableSpots: 12,
          totalSpots: 25,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_4_1',
          reviewerName: 'Mahmoud Samir',
          rating: 4.5,
          comment:
              'Most affordable hourly rate in the area and plenty of open spaces.',
        ),
        ReviewModel(
          id: 'rev_4_2',
          reviewerName: 'Heba Essam',
          rating: 4.3,
          comment:
              'Convenient for long errands near the central commercial district.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_5',
      name: 'Green Plaza Parking',
      city: elShoroukArea,
      area: elShoroukArea,
      latitude: 30.1315,
      longitude: 31.5965,
      distanceKm: 4.2,
      availableSpots: 5,
      totalSpots: 40,
      pricePerHour: 20,
      rating: 4.5,
      imagePath:
          'https://images.unsplash.com/photo-1470224114660-3f6686c562eb?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g5_f0',
          name: 'Ground Floor',
          availableSpots: 0,
          totalSpots: 20,
        ),
        FloorModel(
          id: 'g5_f1',
          name: 'Floor 1',
          availableSpots: 5,
          totalSpots: 20,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_5_1',
          reviewerName: 'Ziad Waleed',
          rating: 4.6,
          comment:
              'Shaded covered bays keep the car cool all afternoon. Highly recommended.',
        ),
        ReviewModel(
          id: 'rev_5_2',
          reviewerName: 'Dina Magdy',
          rating: 4.4,
          comment: 'Easy ramp access for SUVs and fast contactless checkout.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_6',
      name: 'Citystars Smart Garage',
      city: nasrCityArea,
      area: nasrCityArea,
      latitude: 30.0729,
      longitude: 31.3458,
      distanceKm: 1.2,
      availableSpots: 22,
      totalSpots: 120,
      pricePerHour: 30,
      rating: 4.9,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g6_b1',
          name: 'Basement 1',
          availableSpots: 0,
          totalSpots: 30,
        ),
        FloorModel(
          id: 'g6_b2',
          name: 'Basement 2',
          availableSpots: 4,
          totalSpots: 30,
        ),
        FloorModel(
          id: 'g6_f1',
          name: 'Floor 1',
          availableSpots: 8,
          totalSpots: 30,
        ),
        FloorModel(
          id: 'g6_f2',
          name: 'Floor 2',
          availableSpots: 10,
          totalSpots: 30,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_6_1',
          reviewerName: 'Tarek Nabil',
          rating: 5,
          comment:
              'Multi-floor smart guidance makes mall parking effortless even on Fridays.',
        ),
        ReviewModel(
          id: 'rev_6_2',
          reviewerName: 'Rana Sherif',
          rating: 4.8,
          comment:
              'Instant LPR barrier opening and super clean VIP floor access.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_7',
      name: 'Abbas El Akkad Parking',
      city: nasrCityArea,
      area: nasrCityArea,
      latitude: 30.0588,
      longitude: 31.3372,
      distanceKm: 1.8,
      availableSpots: 6,
      totalSpots: 40,
      pricePerHour: 20,
      rating: 4.5,
      imagePath:
          'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g7_f0',
          name: 'Ground Floor',
          availableSpots: 2,
          totalSpots: 20,
        ),
        FloorModel(
          id: 'g7_f1',
          name: 'Floor 1',
          availableSpots: 4,
          totalSpots: 20,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_7_1',
          reviewerName: 'Hazem Reda',
          rating: 4.5,
          comment:
              'Lifesaver on Abbas El Akkad Street where street parking is impossible.',
        ),
        ReviewModel(
          id: 'rev_7_2',
          reviewerName: 'Aya Mamdouh',
          rating: 4.6,
          comment: 'Safe, well-monitored covered floors right by the shops.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_8',
      name: 'Genena Mall Garage',
      city: nasrCityArea,
      area: nasrCityArea,
      latitude: 30.0615,
      longitude: 31.3254,
      distanceKm: 2.4,
      availableSpots: 0,
      totalSpots: 55,
      pricePerHour: 25,
      rating: 4.6,
      imagePath:
          'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g8_b1',
          name: 'Basement 1',
          availableSpots: 0,
          totalSpots: 25,
        ),
        FloorModel(
          id: 'g8_b2',
          name: 'Basement 2',
          availableSpots: 0,
          totalSpots: 30,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_8_1',
          reviewerName: 'Mostafa Gamal',
          rating: 4.7,
          comment:
              'Great central Nasr City location, book early before evening peak hours.',
        ),
        ReviewModel(
          id: 'rev_8_2',
          reviewerName: 'Nadine Fathy',
          rating: 4.5,
          comment: 'Smooth QR entry and helpful attendants near the elevators.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_9',
      name: 'Point 90 Garage',
      city: newCairoArea,
      area: newCairoArea,
      latitude: 30.0204,
      longitude: 31.4946,
      distanceKm: 1.4,
      availableSpots: 17,
      totalSpots: 90,
      pricePerHour: 30,
      rating: 4.8,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g9_b1',
          name: 'Basement 1',
          availableSpots: 0,
          totalSpots: 30,
        ),
        FloorModel(
          id: 'g9_b2',
          name: 'Basement 2',
          availableSpots: 7,
          totalSpots: 30,
        ),
        FloorModel(
          id: 'g9_b3',
          name: 'Basement 3',
          availableSpots: 10,
          totalSpots: 30,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_9_1',
          reviewerName: 'Seif El Din',
          rating: 4.9,
          comment:
              'Right across from AUC gate. Fast smart gate entry and spacious bays.',
        ),
        ReviewModel(
          id: 'rev_9_2',
          reviewerName: 'Farah Alaa',
          rating: 4.7,
          comment: 'Love reserving my floor before heading to the cinema.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_10',
      name: 'Cairo Festival Parking',
      city: newCairoArea,
      area: newCairoArea,
      latitude: 30.0286,
      longitude: 31.4082,
      distanceKm: 2.6,
      availableSpots: 31,
      totalSpots: 150,
      pricePerHour: 35,
      rating: 4.9,
      imagePath:
          'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g10_p1',
          name: 'Level P1',
          availableSpots: 0,
          totalSpots: 40,
        ),
        FloorModel(
          id: 'g10_p2',
          name: 'Level P2',
          availableSpots: 9,
          totalSpots: 40,
        ),
        FloorModel(
          id: 'g10_p3',
          name: 'Level P3',
          availableSpots: 10,
          totalSpots: 35,
        ),
        FloorModel(
          id: 'g10_p4',
          name: 'Level P4',
          availableSpots: 12,
          totalSpots: 35,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_10_1',
          reviewerName: 'Khaled Mansour',
          rating: 5,
          comment:
              'Huge modern underground levels with crystal-clear floor signage.',
        ),
        ReviewModel(
          id: 'rev_10_2',
          reviewerName: 'Laila Hany',
          rating: 4.8,
          comment: 'Zero paper tickets and instant digital checkout.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_11',
      name: 'Concord Plaza Garage',
      city: newCairoArea,
      area: newCairoArea,
      latitude: 30.0172,
      longitude: 31.4795,
      distanceKm: 2.1,
      availableSpots: 4,
      totalSpots: 45,
      pricePerHour: 25,
      rating: 4.7,
      imagePath:
          'https://images.unsplash.com/photo-1470224114660-3f6686c562eb?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
      floors: [
        FloorModel(
          id: 'g11_b1',
          name: 'Basement 1',
          availableSpots: 1,
          totalSpots: 20,
        ),
        FloorModel(
          id: 'g11_b2',
          name: 'Basement 2',
          availableSpots: 3,
          totalSpots: 25,
        ),
      ],
      reviews: [
        ReviewModel(
          id: 'rev_11_1',
          reviewerName: 'sherif Ashraf',
          rating: 4.7,
          comment:
              'Super convenient South 90th spot with shaded underground parking.',
        ),
        ReviewModel(
          id: 'rev_11_2',
          reviewerName: 'Menna Wael',
          rating: 4.6,
          comment: 'Quick entry and very secure late at night.',
        ),
      ],
    ),
  ];

  final List<GarageModel> _garages = [];
  int _nextReviewId = 100;

  void _seedGarages() {
    _garages
      ..clear()
      ..addAll(_initialGarages);
    _nextReviewId = 100;
  }

  String nextReviewId() => 'rev_user_${_nextReviewId++}';

  void resetForTesting() {
    _seedGarages();
  }

  List<GarageModel> getGarages() => List<GarageModel>.unmodifiable(_garages);

  SupportedArea getSupportedArea(String areaName) {
    for (final area in supportedAreas) {
      if (area.name == areaName) {
        return area;
      }
    }
    return supportedAreas.first;
  }

  GarageModel? getGarageById(String garageId) {
    for (final garage in _garages) {
      if (garage.id == garageId) {
        return garage;
      }
    }
    return null;
  }

  void decrementFloorSpot(String garageId, String floorId) {
    final garageIndex = _garages.indexWhere((g) => g.id == garageId);
    if (garageIndex == -1) {
      return;
    }
    final garage = _garages[garageIndex];
    final updatedFloors = garage.floors.map((floor) {
      if (floor.id == floorId && floor.availableSpots > 0) {
        return floor.copyWith(availableSpots: floor.availableSpots - 1);
      }
      return floor;
    }).toList();
    final totalAvailable = updatedFloors.fold<int>(
      0,
      (sum, floor) => sum + floor.availableSpots,
    );
    _garages[garageIndex] = garage.copyWith(
      floors: updatedFloors,
      availableSpots: totalAvailable,
    );
  }

  void incrementFloorSpot(String garageId, String floorId) {
    final garageIndex = _garages.indexWhere((g) => g.id == garageId);
    if (garageIndex == -1) {
      return;
    }
    final garage = _garages[garageIndex];
    final updatedFloors = garage.floors.map((floor) {
      if (floor.id == floorId && floor.availableSpots < floor.totalSpots) {
        return floor.copyWith(availableSpots: floor.availableSpots + 1);
      }
      return floor;
    }).toList();
    final totalAvailable = updatedFloors.fold<int>(
      0,
      (sum, floor) => sum + floor.availableSpots,
    );
    _garages[garageIndex] = garage.copyWith(
      floors: updatedFloors,
      availableSpots: totalAvailable,
    );
  }

  void addReviewToGarage(String garageId, ReviewModel review) {
    final garageIndex = _garages.indexWhere((g) => g.id == garageId);
    if (garageIndex == -1) {
      return;
    }
    final garage = _garages[garageIndex];
    final updatedReviews = <ReviewModel>[review, ...garage.reviews];
    final sum = updatedReviews.fold<double>(
      0.0,
      (total, item) => total + item.rating,
    );
    final averageRating = double.parse(
      (sum / updatedReviews.length).toStringAsFixed(1),
    );
    _garages[garageIndex] = garage.copyWith(
      reviews: updatedReviews,
      rating: averageRating,
    );
  }
}
