import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/push_sender.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../timeline/domain/models/task_status.dart';
import '../../../timeline/presentation/providers/task_provider.dart';
import '../../data/repositories/firestore_notification_repository.dart';
import '../../domain/models/app_notification.dart';
import '../../domain/models/notification_type.dart';
import '../../domain/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return FirestoreNotificationRepository();
});

final notificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(notificationRepositoryProvider).getNotifications(user.uid);
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return 0;
  return ref.watch(notificationRepositoryProvider).unreadCount(user.uid);
});

/// Client-side task deadline hints (not persisted) for the next 7 days.
final upcomingTaskDeadlineHintsProvider = FutureProvider<List<AppNotification>>(
  (ref) async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const [];
    final tasks = await ref.watch(weddingTasksProvider.future);
    final now = DateTime.now();
    final end = now.add(const Duration(days: 7));
    final hints = <AppNotification>[];
    for (final t in tasks) {
      if (t.status == TaskStatus.done) continue;
      if (t.dueDate == null) continue;
      if (t.dueDate!.isBefore(now.subtract(const Duration(days: 1)))) continue;
      if (t.dueDate!.isAfter(end)) continue;
      hints.add(
        AppNotification(
          id: 'hint_${t.id}',
          userId: user.uid,
          type: NotificationType.taskDeadline,
          title: t.title,
          body: 'Due ${t.dueDate!.toIso8601String().substring(0, 10)}',
          isRead: true,
          relatedId: t.id,
          createdAt: t.dueDate,
        ),
      );
    }
    return hints;
  },
);

enum NotificationActionStatus { idle, loading, success, error }

class NotificationActionState {
  const NotificationActionState({
    this.status = NotificationActionStatus.idle,
    this.errorMessage,
  });

  final NotificationActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == NotificationActionStatus.loading;

  NotificationActionState copyWith({
    NotificationActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class NotificationController extends Notifier<NotificationActionState> {
  @override
  NotificationActionState build() => const NotificationActionState();

  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  /// Saves the in-app notification and, when the recipient is
  /// someone else, also pushes it to their phone notification bar.
  /// [pushRoute] is where tapping the push lands (for example
  /// '/payments'). Push failure never blocks the calling flow.
  Future<void> notifyUser({
    required String userId,
    required NotificationType type,
    required String title,
    required String body,
    String? relatedId,
    String? pushRoute,
  }) async {
    try {
      await _repo.createNotification(
        AppNotification(
          id: '',
          userId: userId,
          type: type,
          title: title,
          body: body,
          relatedId: relatedId,
        ),
      );
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
      final me = ref.read(currentUserProvider)?.uid;
      if (me != null && me != userId) {
        // Fire and forget: the in-app record above is the real one.
        PushSender.send(
          userId: userId,
          type: type.firestoreValue,
          title: title,
          body: body,
          relatedId: relatedId,
          route: pushRoute,
        );
      }
    } catch (e) {
      // Non-fatal for the calling flow
      state = state.copyWith(
        status: NotificationActionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _repo.markAsRead(id);
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    state = state.copyWith(
      status: NotificationActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      await _repo.markAllAsRead(user.uid);
      state = state.copyWith(status: NotificationActionStatus.success);
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
    } catch (e) {
      state = state.copyWith(
        status: NotificationActionStatus.error,
        errorMessage: e.toString(),
      );
    }
  }
}

final notificationControllerProvider =
    NotifierProvider<NotificationController, NotificationActionState>(
      NotificationController.new,
    );
