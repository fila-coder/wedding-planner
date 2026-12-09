import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/budget_allocation.dart';
import '../../domain/models/expense.dart';
import '../../domain/repositories/budget_repository.dart';

/// Firestore budget data under `weddings/{weddingId}/allocations` and
/// `weddings/{weddingId}/expenses`.
class FirestoreBudgetRepository implements BudgetRepository {
  FirestoreBudgetRepository({FirebaseFirestore? firestore})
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

  CollectionReference<Map<String, dynamic>> _allocations(String weddingId) =>
      _db.collection('weddings').doc(weddingId).collection('allocations');

  CollectionReference<Map<String, dynamic>> _expenses(String weddingId) =>
      _db.collection('weddings').doc(weddingId).collection('expenses');

  @override
  Future<List<BudgetAllocation>> getAllocations(String weddingId) async {
    try {
      final snap = await _allocations(weddingId).get();
      return snap.docs
          .map((d) => BudgetAllocation.fromMap(d.data()))
          .toList();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load budget allocations',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getAllocations error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading budget allocations.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> saveAllocations(
    String weddingId,
    List<BudgetAllocation> allocations,
  ) async {
    try {
      final batch = _db.batch();
      final now = DateTime.now().toUtc();
      for (final allocation in allocations) {
        final data = allocation
            .copyWith(weddingId: weddingId, updatedAt: now)
            .toMap();
        final ref =
            _allocations(weddingId).doc(allocation.category.firestoreValue);
        batch.set(ref, data);
      }
      await batch.commit();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to save budget allocations',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('saveAllocations error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error saving budget allocations.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Expense>> getExpenses(String weddingId) async {
    try {
      final snap = await _expenses(weddingId)
          .orderBy('date', descending: true)
          .get();
      return snap.docs
          .map((d) => Expense.fromMap(d.id, d.data()))
          .toList();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load expenses',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getExpenses error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading expenses.',
        originalError: e,
      );
    }
  }

  @override
  Stream<List<Expense>> watchExpenses(String weddingId) {
    if (!FirebaseInitializer.isInitialized) {
      return Stream.value(const <Expense>[]);
    }
    final db = _firestore ?? FirebaseFirestore.instance;
    return db
        .collection('weddings')
        .doc(weddingId)
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Expense.fromMap(d.id, d.data())).toList(),
        );
  }

  @override
  Future<Expense> addExpense(Expense expense) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...expense.toMap(),
        'createdAt': now.toIso8601String(),
      };
      final ref = await _expenses(expense.weddingId).add(data);
      return Expense.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to add expense',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('addExpense error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error adding expense.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteExpense(String weddingId, String expenseId) async {
    try {
      await _expenses(weddingId).doc(expenseId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete expense',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deleteExpense error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting expense.',
        originalError: e,
      );
    }
  }
}
