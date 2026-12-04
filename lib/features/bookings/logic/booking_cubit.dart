import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:car_house_app/features/bookings/data/repositories/mock_booking_repository.dart';
import 'package:car_house_app/features/bookings/logic/booking_state.dart';
import 'package:car_house_app/features/home/data/models/floor_model.dart';
import 'package:car_house_app/features/home/data/models/garage_model.dart';
import 'package:car_house_app/features/home/data/repositories/mock_garage_repository.dart';
import 'package:car_house_app/features/payment/data/models/payment_card_model.dart';
import 'package:car_house_app/features/vehicles/data/models/vehicle_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookingCubit extends Cubit<BookingState> {
  BookingCubit({
    MockBookingRepository? bookingRepository,
    MockGarageRepository? garageRepository,
  })  : _bookingRepository = bookingRepository ?? MockBookingRepository.instance,
        _garageRepository = garageRepository ?? MockGarageRepository.instance,
        super(const BookingState());

  final MockBookingRepository _bookingRepository;
  final MockGarageRepository _garageRepository;

  TicketStatus get currentTicketStatus => state.derivedTicketStatus;

  void loadUserBookings(String userId) {
    final allBookings = _bookingRepository.getBookingsForUser(userId);
    final active = _bookingRepository.getActiveOrConfirmedBooking(userId);
    final history = allBookings
        .where((b) => active == null || b.id != active.id)
        .toList();
    emit(
      state.copyWith(
        activeBooking: active,
        clearActiveBooking: active == null,
        historyBookings: history,
        clearError: true,
      ),
    );
  }

  void clearBookings() {
    emit(const BookingState());
  }

  Future<BookingModel?> confirmBooking({
    required String userId,
    required GarageModel garage,
    required FloorModel floor,
    required VehicleModel vehicle,
    required PaymentCardModel card,
  }) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final existing = _bookingRepository.getActiveOrConfirmedBooking(userId);
      if (existing != null) {
        throw const BookingException(
          'You already have an active booking. Complete or cancel it first.',
        );
      }

      final currentGarage = _garageRepository.getGarageById(garage.id) ?? garage;
      final currentFloor = currentGarage.floors.firstWhere(
        (f) => f.id == floor.id,
        orElse: () => floor,
      );
      if (currentFloor.isFull) {
        throw BookingException(
          '${currentFloor.name} just filled up. Please choose another floor.',
        );
      }

      final created = _bookingRepository.createBooking(
        userId: userId,
        garageId: garage.id,
        garageName: garage.name,
        floorId: floor.id,
        floorName: floor.name,
        vehicleId: vehicle.id,
        vehicleModel: vehicle.model,
        vehiclePlate: vehicle.formattedPlate,
        paymentCardId: card.id,
        paymentCardMasked: '•••• ${card.last4}',
        pricePerHour: garage.pricePerHour,
      );

      _garageRepository.decrementFloorSpot(garage.id, floor.id);
      loadUserBookings(userId);
      emit(state.copyWith(isSubmitting: false));
      return created;
    } on BookingException catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
      return null;
    }
  }

  Future<BookingModel?> simulateGateEntry() async {
    final current = state.activeBooking;
    if (current == null || current.status != BookingStatus.confirmed) {
      return null;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final updated = _bookingRepository.updateBooking(
      current.copyWith(
        status: BookingStatus.active,
        enteredAt: DateTime.now(),
      ),
    );
    loadUserBookings(current.userId);
    emit(state.copyWith(isSubmitting: false));
    return updated;
  }

  Future<BookingModel?> extendArrivalWindow({required int minutes}) async {
    const allowedDurations = {15, 30, 45};
    if (!allowedDurations.contains(minutes)) {
      return null;
    }
    final current = state.activeBooking;
    if (current == null ||
        current.status != BookingStatus.confirmed ||
        current.hasExtended) {
      return null;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final updated = _bookingRepository.updateBooking(
      current.copyWith(
        arrivalDeadline: current.arrivalDeadline.add(
          Duration(minutes: minutes),
        ),
        extendedMinutes: minutes,
      ),
    );
    loadUserBookings(current.userId);
    emit(state.copyWith(isSubmitting: false));
    return updated;
  }

  Future<BookingModel?> cancelActiveBooking() async {
    final current = state.activeBooking;
    if (current == null || current.status != BookingStatus.confirmed) {
      return null;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final cancelled = _bookingRepository.updateBooking(
      current.copyWith(
        status: BookingStatus.cancelled,
        cancelledAt: DateTime.now(),
      ),
    );
    _garageRepository.incrementFloorSpot(current.garageId, current.floorId);
    loadUserBookings(current.userId);
    emit(state.copyWith(isSubmitting: false));
    return cancelled;
  }

  Future<BookingModel?> completeActiveBooking() async {
    final current = state.activeBooking;
    if (current == null || current.status != BookingStatus.active) {
      return null;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final exitedAt = DateTime.now();
    final enteredAt = current.enteredAt ?? current.createdAt;
    final elapsedMinutes = exitedAt.difference(enteredAt).inMinutes;
    final billableHours = (elapsedMinutes / 60).ceil().clamp(1, 999);
    final totalCost = billableHours * current.pricePerHour;

    final completed = _bookingRepository.updateBooking(
      current.copyWith(
        enteredAt: enteredAt,
        exitedAt: exitedAt,
        finalAmount: totalCost,
        status: BookingStatus.completed,
      ),
    );
    _garageRepository.incrementFloorSpot(current.garageId, current.floorId);
    loadUserBookings(current.userId);
    emit(state.copyWith(isSubmitting: false));
    return completed;
  }
}
