import 'package:equatable/equatable.dart';

class NotificationPreferencesModel extends Equatable {
  const NotificationPreferencesModel({
    this.bookingUpdates = true,
    this.arrivalReminders = true,
    this.promotionalOffers = false,
  });

  final bool bookingUpdates;
  final bool arrivalReminders;
  final bool promotionalOffers;

  NotificationPreferencesModel copyWith({
    bool? bookingUpdates,
    bool? arrivalReminders,
    bool? promotionalOffers,
  }) {
    return NotificationPreferencesModel(
      bookingUpdates: bookingUpdates ?? this.bookingUpdates,
      arrivalReminders: arrivalReminders ?? this.arrivalReminders,
      promotionalOffers: promotionalOffers ?? this.promotionalOffers,
    );
  }

  @override
  List<Object?> get props => [
        bookingUpdates,
        arrivalReminders,
        promotionalOffers,
      ];
}
