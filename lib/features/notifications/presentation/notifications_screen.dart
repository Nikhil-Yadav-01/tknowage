import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/storage/app_preferences_provider.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../books/domain/models/my_books_tab.dart';
import '../../books/presentation/providers/my_books_controller.dart';
import 'providers/notifications_controller.dart';
import 'widgets/notification_card.dart';
import 'widgets/notifications_header.dart';
import 'widgets/notifications_loading_skeleton.dart';

/// Notifications inbox with status/category filters, search, and read tracking.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  void _navigateToTarget(
    BuildContext context,
    WidgetRef ref,
    NotificationItem item,
  ) {
    switch (item.actionTarget) {
      case NotificationActionTarget.activeRental:
        AppNavigator.toActiveRentalDetails(
          context,
          rentalId: item.referenceId ?? 'rental_001',
        );
      case NotificationActionTarget.rentalHistory:
        AppNavigator.toRentalHistory(context);
      case NotificationActionTarget.myBooks:
        ref.read(myBooksSelectedTabProvider.notifier).state = MyBooksTab.listed;
        AppNavigator.toMyBooks(context);
      case NotificationActionTarget.wallet:
        AppNavigator.toWallet(context);
      case NotificationActionTarget.kycStatus:
        AppNavigator.toKycStatus(context);
      case NotificationActionTarget.explore:
        AppNavigator.toExplore(context);
      case NotificationActionTarget.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(authSessionProvider).isGuest;
    final asyncFeed = ref.watch(notificationsControllerProvider);
    final controller = ref.read(notificationsControllerProvider.notifier);
    final notificationsEnabled = ref.watch(
      appPreferencesProvider.select((p) => p.notificationsEnabled),
    );
    final mutedDismissed = ref.watch(notificationsMutedNoticeDismissedProvider);

    final feed = asyncFeed.valueOrNull;
    final unreadCount = feed?.unreadCount ?? 0;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Notifications',
      hasOwnScroll: true,
      maxWidth: 850,
      actions: [
        if (!isGuest && unreadCount > 0)
          TextButton(
            onPressed: controller.markAllAsRead,
            child: const Text('Mark all read'),
          ),
      ],
      body: isGuest
          ? _buildGuestBody(context)
          : Column(
              children: [
                if (!notificationsEnabled && !mutedDismissed)
                  MutedNotificationsNotice(
                    onDismiss: () {
                      ref
                          .read(notificationsMutedNoticeDismissedProvider.notifier)
                          .state = true;
                    },
                  ),
                NotificationsHeader(
                  searchQuery: feed?.searchQuery ?? '',
                  onSearchChanged: controller.setSearchQuery,
                  selectedStatus:
                      feed?.selectedStatusFilter ?? NotificationStatusFilter.all,
                  onStatusSelected: controller.setStatusFilter,
                  selectedCategory: feed?.selectedCategory,
                  onCategorySelected: controller.setCategoryFilter,
                  unreadCount: unreadCount,
                ),
                Expanded(
                  child: AsyncStateView<NotificationsFeedData>(
                    value: asyncFeed,
                    onRetry: controller.refresh,
                    loading: const NotificationsLoadingSkeleton(),
                    emptyChecker: (data) => data.filteredItems.isEmpty,
                    empty: Center(
                      child: EmptyView(
                        icon: Icons.notifications_none_rounded,
                        title: 'No notifications',
                        message: (feed?.searchQuery.trim().isNotEmpty ?? false)
                            ? 'No notifications match "${feed!.searchQuery}".'
                            : 'Nothing to show for the selected filters.',
                      ),
                    ),
                    builder: (data) {
                      final items = data.filteredItems;
                      return RefreshIndicator(
                        onRefresh: controller.refresh,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return NotificationCard(
                              item: item,
                              onTap: () async {
                                await controller.markAsRead(item.id);
                                if (context.mounted) {
                                  _navigateToTarget(context, ref, item);
                                }
                              },
                              onDelete: () =>
                                  controller.deleteNotification(item.id),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildGuestBody(BuildContext context) {
    final colors = context.colors;
    final guestItem = NotificationsController.buildGuestPromptItem();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        NotificationCard(
          item: guestItem,
          onTap: () => AppNavigator.toLogin(context, clearStack: false),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: () => AppNavigator.toLogin(context, clearStack: false),
            icon: Icon(Icons.login_rounded, size: 18, color: colors.onPrimary),
            label: const Text('Log In'),
          ),
        ),
      ],
    );
  }
}
