import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/notifications/data/dto/notification_dtos.dart';
import 'package:tknowage/features/notifications/data/repositories/mock_notifications_repository.dart';
import 'package:tknowage/features/notifications/domain/models/notification_enums.dart';

void main() {
  group('MockNotificationsRepository Tests', () {
    test('returns default mock notifications with unread items', () async {
      final repo = MockNotificationsRepository();
      final feed = await repo.getNotifications();

      expect(feed.items, isNotEmpty);
      expect(feed.unreadCount, MockNotificationsRepository.defaultUnreadCount);
    });

    test('markAsRead, markAllAsRead, and deleteNotification mutate session state',
        () async {
      final repo = MockNotificationsRepository();
      final initial = await repo.getNotifications();
      final firstUnread = initial.items.firstWhere((n) => !n.isRead);

      await repo.markAsRead(firstUnread.id);
      final afterOne = await repo.getNotifications();
      expect(afterOne.unreadCount, initial.unreadCount - 1);

      await repo.markAllAsRead();
      final afterAll = await repo.getNotifications();
      expect(afterAll.unreadCount, 0);

      await repo.deleteNotification(afterAll.items.first.id);
      final afterDelete = await repo.getNotifications();
      expect(afterDelete.items.length, initial.items.length - 1);
    });

    test('throws ServerFailure on forceError and empty feed on forceEmpty',
        () async {
      final errorRepo = MockNotificationsRepository(
        scenario: MockScenario.forceError,
      );
      expect(errorRepo.getNotifications(), throwsA(isA<ServerFailure>()));

      final emptyRepo = MockNotificationsRepository(
        scenario: MockScenario.forceEmpty,
      );
      final feed = await emptyRepo.getNotifications();
      expect(feed.isEmpty, true);
    });

    test('NotificationDto maps JSON payloads accurately to domain', () {
      final dto = NotificationDto.fromJson({
        'id': 'srv_99',
        'title': 'Payout Processed',
        'message': '₹500 sent to HDFC',
        'category': 'wallet',
        'isRead': false,
        'createdAt': '2026-11-29T10:00:00.000Z',
        'actionTarget': 'wallet',
        'referenceId': 'txn_99',
      });
      final item = dto.toDomain();
      expect(item.id, 'srv_99');
      expect(item.category, NotificationCategory.wallet);
      expect(item.actionTarget, NotificationActionTarget.wallet);
      expect(item.isRead, false);
    });
  });
}
