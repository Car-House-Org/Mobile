import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/models/review_model.dart';

class MockGarageRepository {
  MockGarageRepository._();

  static final MockGarageRepository instance = MockGarageRepository._();

  static const List<String> _standardFacilities = [
    'Covered',
    '24/7 CCTV',
    'Smart Gate',
  ];

  static final List<GarageModel> _seededGarages = [
    const GarageModel(
      id: 'garage_1',
      name: 'El Shorouk Garage',
      city: 'El Shorouk City',
      distanceKm: 1.5,
      availableSpots: 14,
      totalSpots: 60,
      pricePerHour: 25,
      rating: 4.8,
      imagePath: AppAssets.garagePlaceholder,
      isNetworkImage: false,
      facilities: _standardFacilities,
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
      city: 'El Shorouk City',
      distanceKm: 1.9,
      availableSpots: 8,
      totalSpots: 45,
      pricePerHour: 20,
      rating: 4.6,
      imagePath:
          'https://images.unsplash.com/photo-1573348722427-f1d6819fdf98?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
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
      city: 'El Shorouk City',
      distanceKm: 2.7,
      availableSpots: 0,
      totalSpots: 80,
      pricePerHour: 30,
      rating: 4.9,
      imagePath:
          'https://images.unsplash.com/photo-1506521781263-d8422e82f27a?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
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
          comment:
              'Best smart gate setup in El Shorouk. Zero waiting at exit.',
        ),
      ],
    ),
    const GarageModel(
      id: 'garage_4',
      name: 'City Center Parking',
      city: 'El Shorouk City',
      distanceKm: 3.5,
      availableSpots: 19,
      totalSpots: 50,
      pricePerHour: 15,
      rating: 4.4,
      imagePath:
          'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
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
      city: 'El Shorouk City',
      distanceKm: 4.2,
      availableSpots: 5,
      totalSpots: 40,
      pricePerHour: 20,
      rating: 4.5,
      imagePath:
          'https://images.unsplash.com/photo-1470224114660-3f6686c562eb?auto=format&fit=crop&w=800&q=80',
      isNetworkImage: true,
      facilities: _standardFacilities,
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
  ];

  List<GarageModel> getGarages() => List<GarageModel>.unmodifiable(_seededGarages);

  GarageModel? getGarageById(String id) {
    for (final garage in _seededGarages) {
      if (garage.id == id) {
        return garage;
      }
    }
    return null;
  }
}
