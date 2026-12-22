import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/repositories/notifications_repository_provider.dart';
import '../../domain/models/notification_enums.dart';
import '../../domain/models/notification_item.dart';
import '../../domain/models/notifications_feed_data.dart';

export '../../domain/models/notification_enums.dart';
export '../../domain/models/notification_item.dart';
export '../../domain/models/notifications_feed_data.dart';

/// Remembers if the quiet inline muted-notifications strip was dismissed.
final notificationsMutedNoticeDismissedProvider = StateProvider<bool>(
  (ref) => false,
);

/// Shared unread notifications count observed by Home bell badge.
final unreadNotificationsCountProvider = StateProvider<int>(
  (ref) => 0,
);

/// Riverpod controller managing notifications list, filters, and read state.
class NotificationsController
    extends AutoDisposeAsyncNotifier<NotificationsFeedData> {
  static NotificationItem buildGuestPromptItem() {
    return NotificationItem(
      id: 'guest_login_prompt',
      title: 'Login to access notifications',
      message:
          'Sign in to receive and manage rental reminders, order updates, wallet payouts, and account alerts.',
      category: NotificationCategory.system,
      isRead: false,
      createdAt: DateTime.now(),
      actionTarget: NotificationActionTarget.none,
    );
  }

  void _syncUnreadCount(int count) {
    if (ref.read(unreadNotificationsCountProvider) != count) {
      ref.read(unreadNotificationsCountProvider.notifier).state = count;
    }
  }

  @override
  FutureOr<NotificationsFeedData> build() async {
    final session = ref.watch(authSessionProvider);
    if (session.isGuest) {
      Future.microtask(() => _syncUnreadCount(0));
      return NotificationsFeedData(items: [buildGuestPromptItem()]);
    }

    final repository = ref.watch(notificationsRepositoryProvider);
    final feedFuture = repository.getNotifications();
    final countFuture = repository.getUnreadCount();
    final feed = await feedFuture;
    final serverUnreadCount = await countFuture;
    Future.microtask(() => _syncUnreadCount(serverUnreadCount));
    return feed;
  }

  /// Updates the active read-status filter tab (`All`, `Unread`, `Read`).
  void setStatusFilter(NotificationStatusFilter filter) {
    final current = state.valueOrNull;
    if (current == null || current.selectedStatusFilter == filter) return;
    state = AsyncData(current.copyWith(selectedStatusFilter: filter));
  }

  /// Updates the active category filter (`null` selects all categories).
  void setCategoryFilter(NotificationCategory? category) {
    final current = state.valueOrNull;
    if (current == null || current.selectedCategory == category) return;
    state = AsyncData(
      current.copyWith(
        selectedCategory: category,
        clearCategory: category == null,
      ),
    );
  }

  /// Updates the search text used to filter notifications client-side.
  void setSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null || current.searchQuery == query) return;
    state = AsyncData(current.copyWith(searchQuery: query));
  }

  /// Marks a single notification as read optimistically and syncs repository.
  Future<void> markAsRead(String notificationId) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final targetIndex = current.items.indexWhere((n) => n.id == notificationId);
    if (targetIndex == -1 || current.items[targetIndex].isRead) return;

    final prevUnreadCount = ref.read(unreadNotificationsCountProvider);
    final updatedItems = [
      for (final item in current.items)
        item.id == notificationId ? item.copyWith(isRead: true) : item,
    ];
    final nextFeed = current.copyWith(items: updatedItems);
    state = AsyncData(nextFeed);
    _syncUnreadCount(prevUnreadCount > 0 ? prevUnreadCount - 1 : 0);

    try {
      await ref
          .read(notificationsRepositoryProvider)
          .markAsRead(notificationId);
    } catch (e, st) {
      state = AsyncData(current);
      _syncUnreadCount(prevUnreadCount);
      state = AsyncError(e, st);
    }
  }

  /// Marks every notification as read optimistically and syncs repository.
  Future<void> markAllAsRead() async {
    final current = state.valueOrNull;
    final prevUnreadCount = ref.read(unreadNotificationsCountProvider);
    if (current == null ||
        (current.unreadCount == 0 && prevUnreadCount == 0)) {
      return;
    }

    final updatedItems = [
      for (final item in current.items) item.copyWith(isRead: true),
    ];
    final nextFeed = current.copyWith(items: updatedItems);
    state = AsyncData(nextFeed);
    _syncUnreadCount(0);

    try {
      await ref.read(notificationsRepositoryProvider).markAllAsRead();
    } catch (e, st) {
      state = AsyncData(current);
      _syncUnreadCount(prevUnreadCount);
      state = AsyncError(e, st);
    }
  }

  /// Deletes a notification optimistically and syncs repository.
  Future<void> deleteNotification(String notificationId) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedItems =
        current.items.where((item) => item.id != notificationId).toList();
    final nextFeed = current.copyWith(items: updatedItems);
    state = AsyncData(nextFeed);
    _syncUnreadCount(nextFeed.unreadCount);

    try {
      await ref
          .read(notificationsRepositoryProvider)
          .deleteNotification(notificationId);
    } catch (e, st) {
      state = AsyncData(current);
      _syncUnreadCount(current.unreadCount);
      state = AsyncError(e, st);
    }
  }

  /// Pull-to-refresh handler that preserves active filters and search query.
  Future<void> refresh() async {
    final session = ref.read(authSessionProvider);
    if (session.isGuest) {
      state = AsyncData(NotificationsFeedData(items: [buildGuestPromptItem()]));
      _syncUnreadCount(0);
      return;
    }

    final current = state.valueOrNull;
    final statusFilter =
        current?.selectedStatusFilter ?? NotificationStatusFilter.all;
    final category = current?.selectedCategory;
    final query = current?.searchQuery ?? '';

    state = const AsyncLoading<NotificationsFeedData>().copyWithPrevious(state);

    final repository = ref.read(notificationsRepositoryProvider);
    int? serverUnreadCount;
    final nextState = await AsyncValue.guard(() async {
      final feedFuture = repository.getNotifications();
      final countFuture = repository.getUnreadCount();
      final feed = await feedFuture;
      serverUnreadCount = await countFuture;
      return feed.copyWith(
        selectedStatusFilter: statusFilter,
        selectedCategory: category,
        clearCategory: category == null,
        searchQuery: query,
      );
    });

    if (nextState.hasValue && serverUnreadCount != null) {
      _syncUnreadCount(serverUnreadCount!);
    }
    state = nextState;
  }
}

/// Riverpod provider exposing [NotificationsController].
final notificationsControllerProvider = AutoDisposeAsyncNotifierProvider<
    NotificationsController, NotificationsFeedData>(
  NotificationsController.new,
);
