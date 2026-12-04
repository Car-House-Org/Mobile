import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:car_house_app/features/home/data/models/review_model.dart';
import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class SupportedArea extends Equatable {
  const SupportedArea({
    required this.name,
    required this.center,
    this.isAllAreas = false,
  });

  final String name;
  final LatLng center;
  final bool isAllAreas;

  @override
  List<Object?> get props => [name, center, isAllAreas];
}

class GarageModel extends Equatable {
  const GarageModel({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.availableSpots,
    required this.totalSpots,
    required this.pricePerHour,
    required this.rating,
    required this.imagePath,
    required this.isNetworkImage,
    required this.facilities,
    required this.reviews,
    required this.floors,
  });

  final String id;
  final String name;
  final String city;
  final String area;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final int availableSpots;
  final int totalSpots;
  final int pricePerHour;
  final double rating;
  final String imagePath;
  final bool isNetworkImage;
  final List<String> facilities;
  final List<ReviewModel> reviews;
  final List<FloorModel> floors;

  bool get isFull => availableSpots <= 0;

  LatLng get coordinates => LatLng(latitude, longitude);

  GarageModel copyWith({
    String? id,
    String? name,
    String? city,
    String? area,
    double? latitude,
    double? longitude,
    double? distanceKm,
    int? availableSpots,
    int? totalSpots,
    int? pricePerHour,
    double? rating,
    String? imagePath,
    bool? isNetworkImage,
    List<String>? facilities,
    List<ReviewModel>? reviews,
    List<FloorModel>? floors,
  }) {
    return GarageModel(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      distanceKm: distanceKm ?? this.distanceKm,
      availableSpots: availableSpots ?? this.availableSpots,
      totalSpots: totalSpots ?? this.totalSpots,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      rating: rating ?? this.rating,
      imagePath: imagePath ?? this.imagePath,
      isNetworkImage: isNetworkImage ?? this.isNetworkImage,
      facilities: facilities ?? this.facilities,
      reviews: reviews ?? this.reviews,
      floors: floors ?? this.floors,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        city,
        area,
        latitude,
        longitude,
        distanceKm,
        availableSpots,
        totalSpots,
        pricePerHour,
        rating,
        imagePath,
        isNetworkImage,
        facilities,
        reviews,
        floors,
      ];
}
