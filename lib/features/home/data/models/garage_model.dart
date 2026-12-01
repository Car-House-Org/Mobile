import 'package:car_house_app/features/home/data/models/review_model.dart';
import 'package:equatable/equatable.dart';

class GarageModel extends Equatable {
  const GarageModel({
    required this.id,
    required this.name,
    required this.city,
    required this.distanceKm,
    required this.availableSpots,
    required this.totalSpots,
    required this.pricePerHour,
    required this.rating,
    required this.imagePath,
    required this.isNetworkImage,
    required this.facilities,
    required this.reviews,
  });

  final String id;
  final String name;
  final String city;
  final double distanceKm;
  final int availableSpots;
  final int totalSpots;
  final int pricePerHour;
  final double rating;
  final String imagePath;
  final bool isNetworkImage;
  final List<String> facilities;
  final List<ReviewModel> reviews;

  bool get isFull => availableSpots <= 0;

  @override
  List<Object?> get props => [
        id,
        name,
        city,
        distanceKm,
        availableSpots,
        totalSpots,
        pricePerHour,
        rating,
        imagePath,
        isNetworkImage,
        facilities,
        reviews,
      ];
}
