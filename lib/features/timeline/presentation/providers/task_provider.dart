import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/vendor_category_mapping.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/domain/models/notification_type.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../payments/domain/models/payment.dart';
import '../../../payments/domain/models/payment_status.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_task_repository.dart';
import '../../domain/models/default_tasks_config.dart';
import '../../domain/models/task_category.dart';
import '../../domain/models/task_priority.dart';
import '../../domain/models/task_status.dart';
import '../../domain/models/wedding_task.dart';
import '../../domain/repositories/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return FirestoreTaskRepository();
});

final weddingTasksProvider = FutureProvider<List<WeddingTask>>((ref) async {
  final wedding = await ref.watch(currentWeddingProvider.future);
  if (wedding == null) return const [];
  final repo = ref.watch(taskRepositoryProvider);
  final tasks = await repo.getTasks(wedding.id);
  // Best effort: an accepted payment checks the matching to-do task
  // and notifies the couple. A failure here must never hide the list.
  try {
    final checked = await _checkTasksForAcceptedPayments(
      ref,
      wedding.id,
      tasks,
    );
    if (checked) return await repo.getTasks(wedding.id);
  } catch (_) {
    // Keep the loaded tasks.
  }
  return tasks;
});

/// Marks the earliest to-do task in each paid service category as done.
///
/// A category counts as paid when the couple has an accepted
/// (completed) payment for a vendor in that category. Only tasks
/// still marked to-do are checked. Returns true when a task changed,
/// so the caller can reload the list. Notifies the couple once per
/// checked task.
/// Moves the matching task forward from what the couple has paid.
///
/// Half paid sets the task to in-progress (the half state: clock icon,
/// no line through the title). Paid in full sets it to done (checked
/// circle, line through the title). A task only ever moves forward:
/// a done task never goes back to half. Returns true when a task
/// changed, so the caller can reload the list. Notifies the couple
/// once per changed task.
Future<bool> _checkTasksForAcceptedPayments(
  FutureProviderRef<List<WeddingTask>> ref,
  String weddingId,
  List<WeddingTask> tasks,
) async {
  final user = ref.read(currentUserProvider);
  if (user == null) return false;
  final payments = await ref
      .read(paymentRepositoryProvider)
      .getPaymentsForCouple(user.uid);
  final accepted = payments.where(
    (payment) =>
        payment.weddingId == weddingId &&
        payment.status == PaymentStatus.completed,
  );
  if (accepted.isEmpty) return false;
  final bookings = await ref
      .read(bookingRepositoryProvider)
      .getBookingsForCouple(user.uid);
  final bookingById = {
    for (final booking in bookings)
      if (booking.weddingId == weddingId) booking.id: booking,
  };
  final vendors = await ref
      .read(vendorRepositoryProvider)
      .listVendors(const VendorFilters());
  final categoryByVendorId = {
    for (final vendor in vendors) vendor.id: vendor.category,
  };
  // Strongest paid state per task category. A payment with no booking
  // has no agreed price to measure against, so it counts as full.
  final desiredByCategory = <TaskCategory, TaskStatus>{};
  final vendorNameByTaskCategory = <TaskCategory, String>{};
  void consider(TaskCategory category, TaskStatus status, String vendorName) {
    final current = desiredByCategory[category];
    if (current == TaskStatus.done) return;
    if (status == TaskStatus.done || current == null) {
      desiredByCategory[category] = status;
    }
    vendorNameByTaskCategory.putIfAbsent(category, () => vendorName);
  }

  final receivedByBooking = <String, double>{};
  for (final payment in accepted) {
    final bookingId = payment.bookingId;
    if (bookingId != null) {
      receivedByBooking[bookingId] =
          (receivedByBooking[bookingId] ?? 0) + payment.baseAmountEtb;
    }
  }
  for (final entry in receivedByBooking.entries) {
    final booking = bookingById[entry.key];
    if (booking == null) continue;
    final vendorCategory = categoryByVendorId[booking.vendorId];
    if (vendorCategory == null) continue;
    final taskCategory = taskCategoryForVendorCategory(vendorCategory);
    if (taskCategory == null) continue;
    final status = paymentTaskStatus(
      received: entry.value,
      // The agreed price is the total for this couple: paying the
      // agreed 100,000 on a 200,000 listed service is paid in full.
      // The listed price is only the fallback when no payment
      // recorded an agreed price.
      target: bookingPaymentTarget(
        acceptedPayments: accepted,
        bookingId: entry.key,
        listedPrice: booking.targetPriceEtb,
      ),
      current: TaskStatus.todo,
    );
    if (status != null) {
      consider(taskCategory, status, booking.vendorName);
    }
  }
  for (final payment in accepted) {
    if (payment.bookingId != null) continue;
    final vendorCategory = categoryByVendorId[payment.vendorId];
    if (vendorCategory == null) continue;
    final taskCategory = taskCategoryForVendorCategory(vendorCategory);
    if (taskCategory == null) continue;
    consider(taskCategory, TaskStatus.done, payment.vendorName);
  }
  if (desiredByCategory.isEmpty) return false;

  var changed = false;
  for (final entry in desiredByCategory.entries) {
    final open =
        tasks
            .where(
              (task) =>
                  task.category == entry.key && task.status != TaskStatus.done,
            )
            .toList()
          ..sort((a, b) {
            final aDue = a.dueDate;
            final bDue = b.dueDate;
            if (aDue == null && bDue == null) return 0;
            if (aDue == null) return 1;
            if (bDue == null) return -1;
            return aDue.compareTo(bDue);
          });
    if (open.isEmpty) continue;
    final task = open.first;
    // The category's strongest paid state moves this task forward
    // only: half from to-do, full from to-do or half. Done tasks were
    // already filtered out above, so this never moves one back.
    final targetStatus = entry.value;
    if (targetStatus == task.status) continue;
    await ref
        .read(taskRepositoryProvider)
        .updateTaskStatus(
          weddingId: weddingId,
          taskId: task.id,
          status: targetStatus,
        );
    changed = true;
    try {
      await ref
          .read(notificationControllerProvider.notifier)
          .notifyUser(
            userId: user.uid,
            type: NotificationType.taskDeadline,
            title: vendorNameByTaskCategory[entry.key] ?? task.title,
            body:
                targetStatus == TaskStatus.done
                    ? 'Payment accepted - "${task.title}" is done.'
                    : 'Half paid - "${task.title}" is half done.',
            relatedId: task.id,
          );
    } catch (_) {
      // A failed notification must not undo the check.
    }
  }
  return changed;
}

/// The total a booking is measured against when deciding whether
/// its timeline task is half paid or paid in full.
///
/// The agreed price recorded on the most recent accepted payment
/// for the booking wins: it is the price this couple actually
/// agreed after visiting and talking. The listed service price is
/// only the fallback, for bookings whose payments recorded no
/// agreed price (including older records). [acceptedPayments] must
/// be newest first, as the payments repository returns them.
double? bookingPaymentTarget({
  required Iterable<Payment> acceptedPayments,
  required String bookingId,
  required double? listedPrice,
}) {
  for (final payment in acceptedPayments) {
    if (payment.bookingId == bookingId) {
      final agreed = payment.agreedPriceEtb;
      if (agreed != null) return agreed;
    }
  }
  return listedPrice;
}

/// The status a task moves to from what has been paid, or null when
/// it must stay where it is.
///
/// [received] is the accepted amount, [target] the agreed price (or
/// null when there is no price to measure against: any payment then
/// counts as full). Nothing is ever moved back: a done task stays
/// done, and a half-paid task that is already in progress stays there.
TaskStatus? paymentTaskStatus({
  required double received,
  required double? target,
  required TaskStatus current,
}) {
  if (current == TaskStatus.done || received <= 0) return null;
  if (target == null || target <= 0 || received >= target) {
    return TaskStatus.done;
  }
  if (current == TaskStatus.todo) return TaskStatus.inProgress;
  return null;
}

enum TaskActionStatus { idle, loading, success, error }

class TaskActionState {
  const TaskActionState({
    this.status = TaskActionStatus.idle,
    this.errorMessage,
  });

  final TaskActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == TaskActionStatus.loading;

  TaskActionState copyWith({
    TaskActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TaskActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class TaskController extends Notifier<TaskActionState> {
  @override
  TaskActionState build() => const TaskActionState();

  TaskRepository get _repo => ref.read(taskRepositoryProvider);

  Future<bool> addTask({
    required String title,
    String? description,
    required TaskCategory category,
    required TaskPriority priority,
    DateTime? dueDate,
  }) async {
    state = state.copyWith(status: TaskActionStatus.loading, clearError: true);
    try {
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) {
        state = state.copyWith(
          status: TaskActionStatus.error,
          errorMessage: 'No wedding',
        );
        return false;
      }
      await _repo.addTask(
        WeddingTask(
          id: '',
          weddingId: wedding.id,
          title: title.trim(),
          description:
              description?.trim().isEmpty == true ? null : description?.trim(),
          status: TaskStatus.todo,
          category: category,
          priority: priority,
          dueDate: dueDate,
        ),
      );
      state = state.copyWith(status: TaskActionStatus.success);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: TaskActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> setStatus(WeddingTask task, TaskStatus status) async {
    state = state.copyWith(status: TaskActionStatus.loading, clearError: true);
    try {
      await _repo.updateTaskStatus(
        weddingId: task.weddingId,
        taskId: task.id,
        status: status,
      );
      state = state.copyWith(status: TaskActionStatus.success);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: TaskActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteTask(WeddingTask task) async {
    state = state.copyWith(status: TaskActionStatus.loading, clearError: true);
    try {
      await _repo.deleteTask(weddingId: task.weddingId, taskId: task.id);
      state = state.copyWith(status: TaskActionStatus.success);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: TaskActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Seed recommended tasks once if the list is empty.
  Future<bool> seedSuggestedTasks() async {
    state = state.copyWith(status: TaskActionStatus.loading, clearError: true);
    try {
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) return false;
      final existing = await _repo.getTasks(wedding.id);
      if (existing.isNotEmpty) {
        state = state.copyWith(status: TaskActionStatus.success);
        return true;
      }
      final suggested = DefaultTasksConfig.suggestedForWedding(
        weddingId: wedding.id,
        weddingDate: wedding.weddingDate,
      );
      await _repo.seedTasks(wedding.id, suggested);
      state = state.copyWith(status: TaskActionStatus.success);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: TaskActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final taskControllerProvider =
    NotifierProvider<TaskController, TaskActionState>(TaskController.new);
