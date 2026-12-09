import '../models/task_status.dart';
import '../models/wedding_task.dart';

abstract class TaskRepository {
  Future<List<WeddingTask>> getTasks(String weddingId);

  Future<WeddingTask> addTask(WeddingTask task);

  Future<void> updateTask(WeddingTask task);

  Future<void> updateTaskStatus({
    required String weddingId,
    required String taskId,
    required TaskStatus status,
  });

  Future<void> deleteTask({
    required String weddingId,
    required String taskId,
  });

  Future<void> seedTasks(String weddingId, List<WeddingTask> tasks);
}
