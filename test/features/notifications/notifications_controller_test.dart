import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/notifications/data/repositories/mock_notifications_repository.dart';
import 'package:tknowage/features/notifications/data/repositories/notifications_repository_provider.dart';
import 'package:tknowage/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:tknowage/features/notifications/presentation/providers/notifications_controller.dart';

class _ServerCountMismatchRepository extends MockNotificationsRepository {
  @override
  Future<int> getUnreadCount() async => 45;
}

class FailingNotificationsRepository implements NotificationsRepository {
  @override
  Future<NotificationsFeedData> getNotifications() async {
    throw const ServerFailure('Notifications service unavailable', 503);
  }

  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<void> markAsRead(String notificationId) async {
    throw const ServerFailure('Failed to update', 500);
  }

  @override
  Future<void> markAllAsRead() async {
    throw const ServerFailure('Failed to update', 500);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    throw const ServerFailure('Failed to delete', 500);
  }
}

void main() {
  group('NotificationsController Tests', () {
    setUp(() {
      RouteGuards.setAuthenticated();
    });

    tearDown(RouteGuards.reset);

    test('loads notifications and filters by status, category, and search query',
        () async {
      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(
            MockNotificationsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(notificationsControllerProvider, (_, _) {});
      final data = await container.read(notificationsControllerProvider.future);
      expect(data.items.length, 6);
      expect(data.unreadCount, 3);

      final notifier = container.read(notificationsControllerProvider.notifier);
      notifier.setStatusFilter(NotificationStatusFilter.unread);
      expect(
        container.read(notificationsControllerProvider).value!.filteredItems.length,
        3,
      );

      notifier.setCategoryFilter(NotificationCategory.wallet);
      final walletUnread =
          container.read(notificationsControllerProvider).value!.filteredItems;
      expect(walletUnread.length, 1);
      expect(walletUnread.first.id, 'notif_02');

      notifier.setStatusFilter(NotificationStatusFilter.all);
      notifier.setCategoryFilter(null);
      notifier.setSearchQuery('KYC');
      expect(
        container.read(notificationsControllerProvider).value!.filteredItems.length,
        1,
      );
    });

    test('markAsRead, markAllAsRead, and deleteNotification update unread badge',
        () async {
      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(
            MockNotificationsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(notificationsControllerProvider, (_, _) {});
      await container.read(notificationsControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      final notifier = container.read(notificationsControllerProvider.notifier);
      await notifier.markAsRead('notif_01');
      expect(container.read(unreadNotificationsCountProvider), 2);

      await notifier.markAllAsRead();
      expect(container.read(unreadNotificationsCountProvider), 0);

      await notifier.deleteNotification('notif_01');
      expect(
        container.read(notificationsControllerProvider).value!.items.length,
        5,
      );
    });

    test('guest session resolves single login prompt notification and zero unread',
        () async {
      RouteGuards.setGuest();

      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(
            MockNotificationsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(notificationsControllerProvider, (_, _) {});
      final feed = await container.read(notificationsControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      expect(feed.items.length, 1);
      expect(feed.items.first.title, 'Login to access notifications');
      expect(container.read(unreadNotificationsCountProvider), 0);
    });

    test('syncs unread badge from server count even when exceeding loaded items',
        () async {
      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(
            _ServerCountMismatchRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(notificationsControllerProvider, (_, _) {});
      final feed = await container.read(notificationsControllerProvider.future);
      await Future<void>.delayed(Duration.zero);

      expect(feed.items.length, 6);
      expect(container.read(unreadNotificationsCountProvider), 45);

      final notifier = container.read(notificationsControllerProvider.notifier);
      await notifier.markAsRead('notif_01');
      expect(container.read(unreadNotificationsCountProvider), 44);

      await notifier.markAllAsRead();
      expect(container.read(unreadNotificationsCountProvider), 0);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(
            FailingNotificationsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      AsyncValue<NotificationsFeedData>? captured;
      container.listen(notificationsControllerProvider, (_, next) {
        captured = next;
      });

      try {
        await container.read(notificationsControllerProvider.future);
      } catch (_) {}

      expect(captured, isA<AsyncError<NotificationsFeedData>>());
      expect(captured?.error, isA<ServerFailure>());
    });
  });
}
