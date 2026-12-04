import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/features/bookings/data/models/booking_model.dart';
import 'package:equatable/equatable.dart';

class BookingState extends Equatable {
  const BookingState({
    this.activeBooking,
    this.historyBookings = const [],
    this.isSubmitting = false,
    this.errorMessage,
  });

  final BookingModel? activeBooking;
  final List<BookingModel> historyBookings;
  final bool isSubmitting;
  final String? errorMessage;

  bool get hasActiveBooking => activeBooking != null;

  TicketStatus get derivedTicketStatus {
    final active = activeBooking;
    if (active == null) {
      return TicketStatus.none;
    }
    switch (active.status) {
      case BookingStatus.confirmed:
        return TicketStatus.confirmed;
      case BookingStatus.active:
        return TicketStatus.active;
      case BookingStatus.error:
        return TicketStatus.error;
      case BookingStatus.completed:
      case BookingStatus.cancelled:
        return TicketStatus.none;
    }
  }

  BookingState copyWith({
    BookingModel? activeBooking,
    bool clearActiveBooking = false,
    List<BookingModel>? historyBookings,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BookingState(
      activeBooking: clearActiveBooking
          ? null
          : (activeBooking ?? this.activeBooking),
      historyBookings: historyBookings ?? this.historyBookings,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        activeBooking,
        historyBookings,
        isSubmitting,
        errorMessage,
      ];
}
