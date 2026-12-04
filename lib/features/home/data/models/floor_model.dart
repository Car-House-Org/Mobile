import 'package:equatable/equatable.dart';

class FloorModel extends Equatable {
  const FloorModel({
    required this.id,
    required this.name,
    required this.availableSpots,
    required this.totalSpots,
  });

  final String id;
  final String name;
  final int availableSpots;
  final int totalSpots;

  bool get isFull => availableSpots <= 0;

  double get occupancyRatio =>
      totalSpots == 0 ? 1.0 : (totalSpots - availableSpots) / totalSpots;

  FloorModel copyWith({
    String? id,
    String? name,
    int? availableSpots,
    int? totalSpots,
  }) {
    return FloorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      availableSpots: availableSpots ?? this.availableSpots,
      totalSpots: totalSpots ?? this.totalSpots,
    );
  }

  @override
  List<Object?> get props => [id, name, availableSpots, totalSpots];
}
