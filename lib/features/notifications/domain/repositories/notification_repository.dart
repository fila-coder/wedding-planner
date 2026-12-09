import '../models/app_notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications(String userId);

  Stream<List<AppNotification>> watchNotifications(String userId);

  Future<void> createNotification(AppNotification notification);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead(String userId);

  Future<int> unreadCount(String userId);
}
