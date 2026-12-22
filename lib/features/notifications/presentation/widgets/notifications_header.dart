import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/notification_enums.dart';

/// Filter header for Notifications with search bar and optional filter rows:
/// Row 1: Read-status pills (`All`, `Unread`, `Read`)
/// Row 2: Horizontal category filter chips (`All`, `Rentals`, `Orders`, `Wallet`, `KYC`, `System`)
class NotificationsHeader extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final NotificationStatusFilter selectedStatus;
  final ValueChanged<NotificationStatusFilter> onStatusSelected;
  final NotificationCategory? selectedCategory;
  final ValueChanged<NotificationCategory?> onCategorySelected;
  final int unreadCount;
  final bool showStatusFilters;
  final bool showCategories;

  const NotificationsHeader({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.unreadCount,
    this.showStatusFilters = false,
    this.showCategories = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search recent notifications...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
          ),
          if (showStatusFilters) ...[
            const SizedBox(height: 12),
            // Row 1: Read status filter
            Row(
              children: NotificationStatusFilter.values.map((status) {
                final selected = selectedStatus == status;
                final label = status == NotificationStatusFilter.unread &&
                        unreadCount > 0
                    ? '${status.label} ($unreadCount)'
                    : status.label;

                return Padding(
                  padding: EdgeInsets.only(
                    right: status == NotificationStatusFilter.values.last ? 0 : 8,
                  ),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: colors.primary,
                    backgroundColor: colors.surface,
                    side: BorderSide(
                      color: selected ? colors.primary : colors.outlineVariant,
                    ),
                    labelStyle: TextStyle(
                      color:
                          selected ? colors.onPrimary : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) => onStatusSelected(status),
                  ),
                );
              }).toList(),
            ),
          ],
          if (showCategories) ...[
            const SizedBox(height: 8),
            // Row 2: Category filter
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: NotificationCategory.values.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final NotificationCategory? category = index == 0
                      ? null
                      : NotificationCategory.values[index - 1];
                  final selected = selectedCategory == category;
                  final label = category?.label ?? 'All Categories';

                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: colors.secondaryContainer,
                    backgroundColor: colors.surfaceContainerLow,
                    side: BorderSide(
                      color: selected ? colors.primary : colors.outlineVariant,
                    ),
                    labelStyle: TextStyle(
                      color: selected
                          ? colors.onSecondaryContainer
                          : colors.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12,
                    ),
                    onSelected: (_) => onCategorySelected(category),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Quiet inline notice shown once per session when notifications are muted.
class MutedNotificationsNotice extends StatelessWidget {
  final VoidCallback onDismiss;

  const MutedNotificationsNotice({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 16,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Notifications are turned off in Profile settings.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close_rounded,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
