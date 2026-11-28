import 'notification_enums.dart';

/// Pure Dart domain model representing a single in-app notification.
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationCategory category;
  final bool isRead;
  final DateTime createdAt;
  final NotificationActionTarget actionTarget;
  final String? referenceId;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.isRead,
    required this.createdAt,
    this.actionTarget = NotificationActionTarget.none,
    this.referenceId,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    NotificationCategory? category,
    bool? isRead,
    DateTime? createdAt,
    NotificationActionTarget? actionTarget,
    String? referenceId,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      actionTarget: actionTarget ?? this.actionTarget,
      referenceId: referenceId ?? this.referenceId,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'category': category.name,
    'isRead': isRead,
    'createdAt': createdAt.toIso8601String(),
    'actionTarget': actionTarget.name,
    'referenceId': referenceId,
  };

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      category: NotificationCategory.fromString(json['category'] as String?),
      isRead: json['isRead'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      actionTarget: NotificationActionTarget.fromString(
        json['actionTarget'] as String?,
      ),
      referenceId: json['referenceId']?.toString(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          message == other.message &&
          category == other.category &&
          isRead == other.isRead &&
          createdAt == other.createdAt &&
          actionTarget == other.actionTarget &&
          referenceId == other.referenceId;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    message,
    category,
    isRead,
    createdAt,
    actionTarget,
    referenceId,
  );
}
