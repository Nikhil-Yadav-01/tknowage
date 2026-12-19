import '../../domain/models/notification_enums.dart';
import '../../domain/models/notification_item.dart';

/// Backend-ready DTO matching T9A's ASP.NET Core JSON contract.
///
/// Reused by upcoming `HttpNotificationsRepository` once notification endpoints
/// are deployed on the server.
class NotificationDto {
  final String id;
  final String title;
  final String message;
  final String category;
  final bool isRead;
  final String createdAt;
  final String actionTarget;
  final String? referenceId;

  const NotificationDto({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.isRead,
    required this.createdAt,
    required this.actionTarget,
    this.referenceId,
  });

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    final dynamic rawRead = json['isRead'] ?? json['isSeen'];
    final bool parsedRead = rawRead is bool
        ? rawRead
        : (rawRead is num
            ? rawRead != 0
            : rawRead?.toString().toLowerCase() == 'true');
    return NotificationDto(
      id: (json['id'] ?? json['notificationId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      category: (json['category'] ?? json['type'] ?? json['eventCode'] ?? 'system')
          .toString(),
      isRead: parsedRead,
      createdAt:
          (json['createdAt'] ?? json['createdDate'] ?? json['timestamp'] ?? '')
              .toString(),
      actionTarget:
          (json['actionTarget'] ?? json['target'] ?? json['linkUrl'] ?? 'none')
              .toString(),
      referenceId: json['referenceId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'category': category,
    'isRead': isRead,
    'createdAt': createdAt,
    'actionTarget': actionTarget,
    if (referenceId != null) 'referenceId': referenceId,
  };

  /// Maps raw DTO to the immutable domain [NotificationItem].
  NotificationItem toDomain() {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      category: NotificationCategory.fromString(category),
      isRead: isRead,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
      actionTarget: NotificationActionTarget.fromString(actionTarget),
      referenceId: referenceId,
    );
  }
}

/// Request DTO for marking a notification as read on the backend.
class MarkNotificationReadRequestDto {
  final String notificationId;
  final bool isRead;

  const MarkNotificationReadRequestDto({
    required this.notificationId,
    this.isRead = true,
  });

  Map<String, dynamic> toJson() => {
    'notificationId': notificationId,
    'isRead': isRead,
  };
}
