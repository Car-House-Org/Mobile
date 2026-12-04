import 'package:equatable/equatable.dart';

enum BookingStatus { confirmed, active, completed, cancelled, error }

class BookingModel extends Equatable {
  const BookingModel({
    required this.id,
    required this.userId,
    required this.garageId,
    required this.garageName,
    required this.floorId,
    required this.floorName,
    required this.vehicleId,
    required this.vehicleModel,
    required this.vehiclePlate,
    required this.paymentCardId,
    required this.paymentCardMasked,
    required this.pricePerHour,
    required this.depositAmount,
    required this.createdAt,
    required this.arrivalDeadline,
    this.extendedMinutes = 0,
    this.enteredAt,
    this.exitedAt,
    this.cancelledAt,
    this.finalAmount,
    required this.status,
  });

  final String id;
  final String userId;
  final String garageId;
  final String garageName;
  final String floorId;
  final String floorName;
  final String vehicleId;
  final String vehicleModel;
  final String vehiclePlate;
  final String paymentCardId;
  final String paymentCardMasked;
  final int pricePerHour;
  final int depositAmount;
  final DateTime createdAt;
  final DateTime arrivalDeadline;
  final int extendedMinutes;
  final DateTime? enteredAt;
  final DateTime? exitedAt;
  final DateTime? cancelledAt;
  final int? finalAmount;
  final BookingStatus status;

  bool get hasExtended => extendedMinutes > 0;

  int get billableHours {
    final start = enteredAt;
    if (start == null) {
      return 1;
    }
    final end = exitedAt ?? DateTime.now();
    final elapsedMinutes = end.difference(start).inMinutes;
    return (elapsedMinutes / 60).ceil().clamp(1, 999);
  }

  int get totalCost => finalAmount ?? (billableHours * pricePerHour);

  int get remainingDue => (totalCost - depositAmount).clamp(0, totalCost);

  BookingModel copyWith({
    String? id,
    String? userId,
    String? garageId,
    String? garageName,
    String? floorId,
    String? floorName,
    String? vehicleId,
    String? vehicleModel,
    String? vehiclePlate,
    String? paymentCardId,
    String? paymentCardMasked,
    int? pricePerHour,
    int? depositAmount,
    DateTime? createdAt,
    DateTime? arrivalDeadline,
    int? extendedMinutes,
    DateTime? enteredAt,
    DateTime? exitedAt,
    DateTime? cancelledAt,
    int? finalAmount,
    BookingStatus? status,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
      floorId: floorId ?? this.floorId,
      floorName: floorName ?? this.floorName,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      paymentCardId: paymentCardId ?? this.paymentCardId,
      paymentCardMasked: paymentCardMasked ?? this.paymentCardMasked,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      depositAmount: depositAmount ?? this.depositAmount,
      createdAt: createdAt ?? this.createdAt,
      arrivalDeadline: arrivalDeadline ?? this.arrivalDeadline,
      extendedMinutes: extendedMinutes ?? this.extendedMinutes,
      enteredAt: enteredAt ?? this.enteredAt,
      exitedAt: exitedAt ?? this.exitedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      finalAmount: finalAmount ?? this.finalAmount,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        garageId,
        garageName,
        floorId,
        floorName,
        vehicleId,
        vehicleModel,
        vehiclePlate,
        paymentCardId,
        paymentCardMasked,
        pricePerHour,
        depositAmount,
        createdAt,
        arrivalDeadline,
        extendedMinutes,
        enteredAt,
        exitedAt,
        cancelledAt,
        finalAmount,
        status,
      ];
}
