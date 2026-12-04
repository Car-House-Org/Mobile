import 'dart:math';

import 'package:car_house_app/features/bookings/data/models/booking_model.dart';

class BookingException implements Exception {
  const BookingException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MockBookingRepository {
  MockBookingRepository._();

  static final MockBookingRepository instance = MockBookingRepository._();

  static const String _ticketAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  final List<BookingModel> _bookings = [];
  final Random _random = Random();

  void resetForTesting() {
    _bookings.clear();
  }

  String _generateTicketId() {
    while (true) {
      final code = List<String>.generate(
        4,
        (_) => _ticketAlphabet[_random.nextInt(_ticketAlphabet.length)],
      ).join();
      final candidate = 'CH-$code';
      if (!_bookings.any((b) => b.id == candidate)) {
        return candidate;
      }
    }
  }

  List<BookingModel> getBookingsForUser(String userId) {
    final userBookings = _bookings.where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<BookingModel>.unmodifiable(userBookings);
  }

  BookingModel? getActiveOrConfirmedBooking(String userId) {
    for (final booking in _bookings) {
      if (booking.userId == userId &&
          (booking.status == BookingStatus.confirmed ||
              booking.status == BookingStatus.active ||
              booking.status == BookingStatus.error)) {
        return booking;
      }
    }
    return null;
  }

  BookingModel createBooking({
    required String userId,
    required String garageId,
    required String garageName,
    required String floorId,
    required String floorName,
    required String vehicleId,
    required String vehicleModel,
    required String vehiclePlate,
    required String paymentCardId,
    required String paymentCardMasked,
    required int pricePerHour,
  }) {
    if (getActiveOrConfirmedBooking(userId) != null) {
      throw const BookingException(
        'You already have an active booking. Complete or cancel it first.',
      );
    }

    final createdAt = DateTime.now();
    final booking = BookingModel(
      id: _generateTicketId(),
      userId: userId,
      garageId: garageId,
      garageName: garageName,
      floorId: floorId,
      floorName: floorName,
      vehicleId: vehicleId,
      vehicleModel: vehicleModel,
      vehiclePlate: vehiclePlate,
      paymentCardId: paymentCardId,
      paymentCardMasked: paymentCardMasked,
      pricePerHour: pricePerHour,
      depositAmount: pricePerHour,
      createdAt: createdAt,
      arrivalDeadline: createdAt.add(const Duration(minutes: 15)),
      extendedMinutes: 0,
      status: BookingStatus.confirmed,
    );

    _bookings.add(booking);
    return booking;
  }

  BookingModel updateBooking(BookingModel updated) {
    final index = _bookings.indexWhere((b) => b.id == updated.id);
    if (index == -1) {
      _bookings.add(updated);
      return updated;
    }
    _bookings[index] = updated;
    return updated;
  }
}
