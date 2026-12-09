import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/task_status.dart';
import '../../domain/models/wedding_task.dart';
import '../../domain/repositories/task_repository.dart';

/// Tasks under `weddings/{weddingId}/tasks`.
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db {
    if (!FirebaseInitializer.isInitialized) {
      throw const ConfigurationException(
        message:
            'Firebase is not initialized. Run flutterfire configure and enable Firestore.',
      );
    }
    return _firestore ?? FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _tasks(String weddingId) =>
      _db.collection('weddings').doc(weddingId).collection('tasks');

  @override
  Future<List<WeddingTask>> getTasks(String weddingId) async {
    try {
      final snap = await _tasks(weddingId).get();
      final list =
          snap.docs.map((d) => WeddingTask.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final ad = a.dueDate ?? DateTime(9999);
        final bd = b.dueDate ?? DateTime(9999);
        return ad.compareTo(bd);
      });
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load tasks',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getTasks error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading tasks.',
        originalError: e,
      );
    }
  }

  @override
  Future<WeddingTask> addTask(WeddingTask task) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...task.toMap(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      final ref = await _tasks(task.weddingId).add(data);
      return WeddingTask.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to add task',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('addTask error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error adding task.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateTask(WeddingTask task) async {
    try {
      final data = {
        ...task.toMap(),
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      await _tasks(task.weddingId).doc(task.id).update(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update task',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateTask error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating task.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateTaskStatus({
    required String weddingId,
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      await _tasks(weddingId).doc(taskId).update({
        'status': status.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update task status',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateTaskStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating task status.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteTask({
    required String weddingId,
    required String taskId,
  }) async {
    try {
      await _tasks(weddingId).doc(taskId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete task',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deleteTask error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting task.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> seedTasks(String weddingId, List<WeddingTask> tasks) async {
    try {
      final batch = _db.batch();
      final now = DateTime.now().toUtc().toIso8601String();
      for (final task in tasks) {
        final ref = _tasks(weddingId).doc();
        batch.set(ref, {
          ...task.toMap(),
          'weddingId': weddingId,
          'createdAt': now,
          'updatedAt': now,
        });
      }
      await batch.commit();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to seed tasks',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('seedTasks error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error seeding tasks.',
        originalError: e,
      );
    }
  }
}
