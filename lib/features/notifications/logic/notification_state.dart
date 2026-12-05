import 'package:car_house_app/features/notifications/data/models/app_notification_model.dart';
import 'package:car_house_app/features/notifications/data/models/notification_preferences_model.dart';
import 'package:equatable/equatable.dart';

class NotificationState extends Equatable {
  const NotificationState({
    this.notifications = const [],
    this.preferences = const NotificationPreferencesModel(),
  });

  final List<AppNotificationModel> notifications;
  final NotificationPreferencesModel preferences;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationState copyWith({
    List<AppNotificationModel>? notifications,
    NotificationPreferencesModel? preferences,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      preferences: preferences ?? this.preferences,
    );
  }

  @override
  List<Object?> get props => [notifications, preferences];
}
