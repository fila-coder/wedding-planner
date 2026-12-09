import 'task_category.dart';
import 'task_priority.dart';
import 'task_status.dart';

class WeddingTask {
  const WeddingTask({
    required this.id,
    required this.weddingId,
    required this.title,
    required this.status,
    required this.category,
    required this.priority,
    this.description,
    this.dueDate,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String weddingId;
  final String title;
  final String? description;
  final TaskStatus status;
  final TaskCategory category;
  final TaskPriority priority;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'title': title,
        'description': description,
        'status': status.firestoreValue,
        'category': category.firestoreValue,
        'priority': priority.firestoreValue,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory WeddingTask.fromMap(String id, Map<String, dynamic> map) {
    return WeddingTask(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      status: TaskStatus.fromString(map['status'] as String?),
      category: TaskCategory.fromString(map['category'] as String?),
      priority: TaskPriority.fromString(map['priority'] as String?),
      dueDate: map['dueDate'] != null
          ? DateTime.tryParse(map['dueDate'] as String)
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }

  WeddingTask copyWith({
    String? title,
    String? description,
    TaskStatus? status,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? updatedAt,
  }) {
    return WeddingTask(
      id: id,
      weddingId: weddingId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
