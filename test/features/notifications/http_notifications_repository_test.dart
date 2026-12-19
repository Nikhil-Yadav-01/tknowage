import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/notifications/data/repositories/http_notifications_repository.dart';

class _FakeNotificationAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, dynamic> _responses = {};

  void on(String pathSubstring, dynamic body) {
    _responses[pathSubstring] = body;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    for (final entry in _responses.entries) {
      if (options.path.contains(entry.key)) {
        return ResponseBody.fromString(
          jsonEncode(entry.value),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
    }
    return ResponseBody.fromString(
      jsonEncode({'statusCode': 200, 'data': []}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _FakeNotificationAdapter adapter;
  late ApiClient apiClient;
  late HttpNotificationsRepository repo;

  setUp(() {
    adapter = _FakeNotificationAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio)..setAuthToken('jwt_user');
    repo = HttpNotificationsRepository(
      apiClient,
      isGuestSession: () => false,
    );
  });

  test('getNotifications and getUnreadCount hit singular /api/Notification routes',
      () async {
    adapter.on(ApiEndpoints.notificationsCount, {
      'statusCode': 200,
      'data': {'count': 4},
    });
    adapter.on(ApiEndpoints.notifications, {
      'statusCode': 200,
      'data': [
        {
          'id': 12,
          'title': 'Order Shipped',
          'body': 'Your book is on the way',
          'eventCode': 'order',
          'isSeen': false,
          'createdDate': '2026-12-19T08:00:00Z',
        },
        {
          'id': 11,
          'title': 'Welcome',
          'message': 'Thanks for joining T9A',
          'type': 'system',
          'isRead': true,
          'createdAt': '2026-12-18T10:00:00Z',
        },
      ],
    });

    final feed = await repo.getNotifications();
    expect(feed.items.length, 2);
    expect(feed.items.first.id, '12');
    expect(feed.items.first.isRead, isFalse);
    expect(feed.items.first.message, 'Your book is on the way');
    expect(feed.unreadCount, 1);

    final count = await repo.getUnreadCount();
    expect(count, 4);
  });

  test('markAsRead and markAllAsRead POST to live endpoints; delete throws ValidationFailure',
      () async {
    await repo.markAsRead('12');
    await repo.markAllAsRead();

    expect(
      adapter.requests.any(
        (r) => r.method == 'POST' && r.path == ApiEndpoints.markNotificationRead('12'),
      ),
      isTrue,
    );
    expect(
      adapter.requests.any(
        (r) => r.method == 'POST' && r.path == ApiEndpoints.markAllNotificationsRead,
      ),
      isTrue,
    );
    await expectLater(
      repo.deleteNotification('12'),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
