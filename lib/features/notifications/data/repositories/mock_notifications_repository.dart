import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/notification_enums.dart';
import '../../domain/models/notification_item.dart';
import '../../domain/models/notifications_feed_data.dart';
import '../../domain/repositories/notifications_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [NotificationsRepository].
///
/// Serves realistic T9A notifications with stateful session read/delete
/// persistence until live server `/api/Notifications` endpoints go live.
class MockNotificationsRepository implements NotificationsRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  MockNotificationsRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  }) : _items = _buildDefaultItems();

  final List<NotificationItem> _items;

  /// Number of unread items initially in the default mock dataset.
  static const int defaultUnreadCount = 3;

  static List<NotificationItem> _buildDefaultItems() {
    final now = DateTime.now();
    return [
      NotificationItem(
        id: 'notif_01',
        title: 'Rental due in 2 days',
        message:
            '"Clean Architecture" return is scheduled for Friday. Extend or book a pickup on time.',
        category: NotificationCategory.rental,
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 25)),
        actionTarget: NotificationActionTarget.activeRental,
        referenceId: 'rental_001',
      ),
      NotificationItem(
        id: 'notif_02',
        title: 'Payout credited to wallet',
        message:
            '₹420.00 rental earnings from "Atomic Habits" have been added to your available balance.',
        category: NotificationCategory.wallet,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
        actionTarget: NotificationActionTarget.wallet,
      ),
      NotificationItem(
        id: 'notif_03',
        title: 'KYC verification approved',
        message:
            'Your PAN and Aadhaar details are verified. Full rental and payout limits are now active.',
        category: NotificationCategory.kyc,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 6)),
        actionTarget: NotificationActionTarget.kycStatus,
      ),
      NotificationItem(
        id: 'notif_04',
        title: 'New order confirmed',
        message:
            'Your purchase order for "The Pragmatic Programmer" has been confirmed by the lister.',
        category: NotificationCategory.order,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        actionTarget: NotificationActionTarget.rentalHistory,
      ),
      NotificationItem(
        id: 'notif_05',
        title: 'Listing live near Koramangala',
        message:
            'Your copy of "Deep Work" is now visible to readers within 5 km.',
        category: NotificationCategory.rental,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 2)),
        actionTarget: NotificationActionTarget.myBooks,
      ),
      NotificationItem(
        id: 'notif_06',
        title: 'Weekend reading picks are live',
        message:
            'Explore 20+ newly added tech and fiction paperbacks available under ₹49/day.',
        category: NotificationCategory.system,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 4)),
        actionTarget: NotificationActionTarget.explore,
      ),
    ];
  }

  Future<void> _delayAndGuard() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Unable to load notifications.', 500);
    }
  }

  @override
  Future<NotificationsFeedData> getNotifications() async {
    await _delayAndGuard();

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const NotificationsFeedData(items: []);
    }

    if (scenario == MockScenario.randomSimulation) {
      final roll = Random().nextDouble();
      if (roll < 0.15) {
        throw const NetworkFailure(
          'Simulated connection timeout while loading notifications.',
        );
      }
    }

    return NotificationsFeedData(items: List.unmodifiable(_items));
  }

  @override
  Future<int> getUnreadCount() async {
    await _delayAndGuard();
    return _items.where((n) => !n.isRead).length;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _delayAndGuard();
    final idx = _items.indexWhere((n) => n.id == notificationId);
    if (idx != -1 && !_items[idx].isRead) {
      _items[idx] = _items[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    await _delayAndGuard();
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _delayAndGuard();
    _items.removeWhere((n) => n.id == notificationId);
  }
}
