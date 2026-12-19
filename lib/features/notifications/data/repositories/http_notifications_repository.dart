import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/notifications_feed_data.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../dto/notification_dtos.dart';

/// Live HTTP implementation of [NotificationsRepository] backed by
/// `https://api.tknowage.in/api/Notification`.
class HttpNotificationsRepository implements NotificationsRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;

  const HttpNotificationsRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
  }) : _readIsGuestSession = isGuestSession;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuth() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to access notifications.',
        401,
      );
    }
  }

  @override
  Future<NotificationsFeedData> getNotifications() async {
    _requireAuth();
    final result = await _apiClient.get<List<NotificationDto>>(
      endpoint: ApiEndpoints.notifications,
      queryParameters: const {'take': 30},
      parser: (data) {
        final rawList = _extractList(data);
        return rawList.map(NotificationDto.fromJson).toList();
      },
    );

    final dtos = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
    return NotificationsFeedData(
      items: dtos.map((d) => d.toDomain()).toList(),
    );
  }

  @override
  Future<int> getUnreadCount() async {
    if (!_hasAuthenticatedUser) return 0;
    final result = await _apiClient.get<int>(
      endpoint: ApiEndpoints.notificationsCount,
      parser: _parseCount,
    );
    return result.fold(
      onSuccess: (count) => count < 0 ? 0 : count,
      onFailure: (_, _) => 0,
    );
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    _requireAuth();
    final cleanId = notificationId.trim();
    if (cleanId.isEmpty) {
      throw const ValidationFailure('Invalid notification ID.');
    }
    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.markNotificationRead(cleanId),
      parser: (_) {},
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> markAllAsRead() async {
    _requireAuth();
    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.markAllNotificationsRead,
      parser: (_) {},
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    throw const ValidationFailure(
      'Deleting notifications is not supported by the server yet.',
    );
  }

  static List<Map<String, dynamic>> _extractList(dynamic data) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in const ['notifications', 'items', 'data', 'records']) {
        final candidate = data[key];
        if (candidate is List) {
          return candidate.whereType<Map<String, dynamic>>().toList();
        }
      }
    }
    return const [];
  }

  static int _parseCount(dynamic data) {
    if (data is int) return data;
    if (data is num) return data.toInt();
    if (data is String) return int.tryParse(data.trim()) ?? 0;
    if (data is Map<String, dynamic>) {
      for (final key in const ['count', 'unreadCount', 'unread', 'total']) {
        final val = data[key];
        if (val is num) return val.toInt();
        if (val is String) {
          final parsed = int.tryParse(val.trim());
          if (parsed != null) return parsed;
        }
      }
    }
    return 0;
  }
}
