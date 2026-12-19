import '../models/notifications_feed_data.dart';

/// Abstract contract for fetching and mutating user notifications.
///
/// Backed by live `/api/Notification` endpoints via `HttpNotificationsRepository`.
abstract class NotificationsRepository {
  /// Fetches all notifications for the signed-in user.
  Future<NotificationsFeedData> getNotifications();

  /// Fetches the live unread notification badge count.
  Future<int> getUnreadCount();

  /// Marks a single notification as read on the data source.
  Future<void> markAsRead(String notificationId);

  /// Marks every notification as read on the data source.
  Future<void> markAllAsRead();

  /// Deletes/dismisses a notification from the user's inbox.
  Future<void> deleteNotification(String notificationId);
}
