import 'task_category.dart';
import 'task_priority.dart';
import 'task_status.dart';
import 'wedding_task.dart';

/// Suggested starter tasks — configuration, not hard-coded UI strings in logic.
class DefaultTasksConfig {
  DefaultTasksConfig._();

  /// Relative days before wedding date for suggested due dates.
  static List<WeddingTask> suggestedForWedding({
    required String weddingId,
    required DateTime weddingDate,
  }) {
    WeddingTask t({
      required String title,
      required TaskCategory category,
      required TaskPriority priority,
      required int daysBefore,
      String? description,
    }) {
      return WeddingTask(
        id: '',
        weddingId: weddingId,
        title: title,
        description: description,
        status: TaskStatus.todo,
        category: category,
        priority: priority,
        dueDate: weddingDate.subtract(Duration(days: daysBefore)),
      );
    }

    return [
      t(
        title: 'Book venue',
        category: TaskCategory.venue,
        priority: TaskPriority.high,
        daysBefore: 180,
      ),
      t(
        title: 'Book photographer',
        category: TaskCategory.photography,
        priority: TaskPriority.high,
        daysBefore: 120,
      ),
      t(
        title: 'Order decorations',
        category: TaskCategory.decorations,
        priority: TaskPriority.medium,
        daysBefore: 60,
      ),
      t(
        title: 'Choose wedding clothing',
        category: TaskCategory.clothing,
        priority: TaskPriority.high,
        daysBefore: 90,
      ),
      t(
        title: 'Book makeup artist',
        category: TaskCategory.makeup,
        priority: TaskPriority.medium,
        daysBefore: 45,
      ),
      t(
        title: 'Send invitations',
        category: TaskCategory.invitations,
        priority: TaskPriority.high,
        daysBefore: 30,
      ),
      t(
        title: 'Finalize guest list',
        category: TaskCategory.guests,
        priority: TaskPriority.high,
        daysBefore: 40,
      ),
      t(
        title: 'Confirm catering',
        category: TaskCategory.catering,
        priority: TaskPriority.high,
        daysBefore: 50,
      ),
      t(
        title: 'Book videographer',
        category: TaskCategory.videography,
        priority: TaskPriority.high,
        daysBefore: 120,
      ),
      t(
        title: 'Arrange transport',
        category: TaskCategory.transportation,
        priority: TaskPriority.medium,
        daysBefore: 30,
      ),
      t(
        title: 'Order cake',
        category: TaskCategory.cake,
        priority: TaskPriority.medium,
        daysBefore: 30,
      ),
      t(
        title: 'Book music / DJ',
        category: TaskCategory.music,
        priority: TaskPriority.medium,
        daysBefore: 45,
      ),
      t(
        title: 'Review remaining payments',
        category: TaskCategory.payments,
        priority: TaskPriority.medium,
        daysBefore: 14,
      ),
    ];
  }
}
