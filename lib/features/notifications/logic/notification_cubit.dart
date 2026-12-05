import 'package:car_house_app/core/services/local_notification_service.dart';
import 'package:car_house_app/features/notifications/data/models/app_notification_model.dart';
import 'package:car_house_app/features/notifications/data/models/notification_preferences_model.dart';
import 'package:car_house_app/features/notifications/logic/notification_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit({
    LocalNotificationService? notificationService,
  })  : _notificationService =
            notificationService ?? LocalNotificationService.instance,
        super(
          NotificationState(
            notifications: [
              AppNotificationModel(
                id: 'notif_welcome',
                title: 'Welcome to CarHouse',
                body:
                    'Book parking floors ahead of arrival and track your live session from Active Ticket.',
                createdAt: DateTime.now(),
                category: NotificationCategory.promo,
                isRead: false,
              ),
            ],
          ),
        );

  final LocalNotificationService _notificationService;
  int _nextId = 1;

  bool _isCategoryEnabled(NotificationCategory category) {
    final prefs = state.preferences;
    switch (category) {
      case NotificationCategory.bookingConfirmed:
      case NotificationCategory.gateEntry:
      case NotificationCategory.bookingCompleted:
      case NotificationCategory.bookingCancelled:
        return prefs.bookingUpdates;
      case NotificationCategory.arrivalExtended:
        return prefs.arrivalReminders;
      case NotificationCategory.promo:
        return prefs.promotionalOffers;
    }
  }

  Future<void> pushNotification({
    required String title,
    required String body,
    required NotificationCategory category,
    String? bookingId,
    bool triggerSystemBanner = true,
  }) async {
    if (!_isCategoryEnabled(category)) {
      return;
    }

    final notificationId = _nextId++;
    final item = AppNotificationModel(
      id: 'notif_$notificationId',
      title: title,
      body: body,
      createdAt: DateTime.now(),
      category: category,
      isRead: false,
      bookingId: bookingId,
    );

    emit(
      state.copyWith(
        notifications: <AppNotificationModel>[item, ...state.notifications],
      ),
    );

    if (triggerSystemBanner) {
      await _notificationService.showNotification(
        id: notificationId,
        title: title,
        body: body,
      );
    }
  }

  void markAsRead(String id) {
    final updated = state.notifications
        .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
        .toList();
    emit(state.copyWith(notifications: updated));
  }

  void markAllAsRead() {
    if (state.unreadCount == 0) {
      return;
    }
    final updated =
        state.notifications.map((item) => item.copyWith(isRead: true)).toList();
    emit(state.copyWith(notifications: updated));
  }

  void clearAll() {
    if (state.notifications.isEmpty) {
      return;
    }
    emit(state.copyWith(notifications: const []));
  }

  void updatePreferences(NotificationPreferencesModel updated) {
    emit(state.copyWith(preferences: updated));
  }
}
