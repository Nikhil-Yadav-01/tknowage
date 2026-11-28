import '../models/notifications_feed_data.dart';

/// Abstract contract for fetching and mutating user notifications.
///
/// Backed currently by [MockNotificationsRepository] and structured to match
/// upcoming backend `/api/Notifications` endpoints.
abstract class NotificationsRepository {
  /// Fetches all notifications for the signed-in user.
  Future<NotificationsFeedData> getNotifications();

  /// Marks a single notification as read on the data source.
  Future<void> markAsRead(String notificationId);

  /// Marks every notification as read on the data source.
  Future<void> markAllAsRead();

  /// Deletes/dismisses a notification from the user's inbox.
  Future<void> deleteNotification(String notificationId);
}
