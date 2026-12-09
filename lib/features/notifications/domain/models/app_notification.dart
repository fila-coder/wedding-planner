import 'notification_type.dart';

/// In-app notification stored per user.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    this.relatedId,
    this.createdAt,
  });

  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final bool isRead;
  /// Optional link to booking / task / etc.
  final String? relatedId;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'type': type.firestoreValue,
        'title': title,
        'body': body,
        'isRead': isRead,
        'relatedId': relatedId,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      userId: map['userId'] as String? ?? '',
      type: NotificationType.fromString(map['type'] as String?),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      isRead: map['isRead'] as bool? ?? false,
      relatedId: map['relatedId'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
