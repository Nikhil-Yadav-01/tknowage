import 'notification_enums.dart';
import 'notification_item.dart';

/// Pure Dart domain model encapsulating Notifications state and client filters.
class NotificationsFeedData {
  final List<NotificationItem> items;
  final NotificationStatusFilter selectedStatusFilter;
  final NotificationCategory? selectedCategory;
  final String searchQuery;

  const NotificationsFeedData({
    required this.items,
    this.selectedStatusFilter = NotificationStatusFilter.all,
    this.selectedCategory,
    this.searchQuery = '',
  });

  bool get isEmpty => items.isEmpty;

  int get unreadCount => items.where((item) => !item.isRead).length;

  /// Items filtered by active read-status tab, category chip, and search text.
  List<NotificationItem> get filteredItems {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    return items.where((item) {
      final matchesStatus = switch (selectedStatusFilter) {
        NotificationStatusFilter.all => true,
        NotificationStatusFilter.unread => !item.isRead,
        NotificationStatusFilter.read => item.isRead,
      };
      if (!matchesStatus) return false;

      if (selectedCategory != null && item.category != selectedCategory) {
        return false;
      }

      if (normalizedQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(normalizedQuery) ||
          item.message.toLowerCase().contains(normalizedQuery) ||
          item.category.label.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  NotificationsFeedData copyWith({
    List<NotificationItem>? items,
    NotificationStatusFilter? selectedStatusFilter,
    NotificationCategory? selectedCategory,
    bool clearCategory = false,
    String? searchQuery,
  }) {
    return NotificationsFeedData(
      items: items ?? this.items,
      selectedStatusFilter:
          selectedStatusFilter ?? this.selectedStatusFilter,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.toJson()).toList(),
    'selectedStatusFilter': selectedStatusFilter.name,
    'selectedCategory': selectedCategory?.name,
    'searchQuery': searchQuery,
  };

  factory NotificationsFeedData.fromJson(Map<String, dynamic> json) {
    final categoryName = json['selectedCategory'] as String?;
    return NotificationsFeedData(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      selectedStatusFilter: NotificationStatusFilter.values.firstWhere(
        (s) => s.name == (json['selectedStatusFilter'] as String?),
        orElse: () => NotificationStatusFilter.all,
      ),
      selectedCategory: categoryName != null
          ? NotificationCategory.fromString(categoryName)
          : null,
      searchQuery: json['searchQuery'] as String? ?? '',
    );
  }
}
