import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  const ReviewModel({
    required this.id,
    required this.reviewerName,
    required this.rating,
    required this.comment,
  });

  final String id;
  final String reviewerName;
  final double rating;
  final String comment;

  @override
  List<Object?> get props => [id, reviewerName, rating, comment];
}
