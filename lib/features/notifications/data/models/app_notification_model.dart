import 'package:equatable/equatable.dart';

enum NotificationCategory {
  bookingConfirmed,
  arrivalExtended,
  gateEntry,
  bookingCompleted,
  bookingCancelled,
  promo,
}

class AppNotificationModel extends Equatable {
  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.category,
    this.isRead = false,
    this.bookingId,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationCategory category;
  final bool isRead;
  final String? bookingId;

  AppNotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    NotificationCategory? category,
    bool? isRead,
    String? bookingId,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      bookingId: bookingId ?? this.bookingId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        createdAt,
        category,
        isRead,
        bookingId,
      ];
}
