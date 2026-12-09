import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/payment_status.dart';
import '../../domain/repositories/payment_repository.dart';

/// Firestore collection: `payments`
class FirestorePaymentRepository implements PaymentRepository {
  FirestorePaymentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'payments';

  FirebaseFirestore get _db {
    if (!FirebaseInitializer.isInitialized) {
      throw const ConfigurationException(
        message:
            'Firebase is not initialized. Run flutterfire configure and enable Firestore.',
      );
    }
    return _firestore ?? FirebaseFirestore.instance;
  }

  List<Payment> _mapDocs(QuerySnapshot<Map<String, dynamic>> snap) {
    final list =
        snap.docs.map((d) => Payment.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => (b.createdAt ?? DateTime(0))
        .compareTo(a.createdAt ?? DateTime(0)));
    return list;
  }

  @override
  Future<List<Payment>> getPaymentsForCouple(String coupleId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('coupleId', isEqualTo: coupleId)
          .limit(50)
          .get();
      return _mapDocs(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load payments',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getPaymentsForCouple error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading payments.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Payment>> getPaymentsForVendor(String vendorId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('vendorId', isEqualTo: vendorId)
          .limit(50)
          .get();
      return _mapDocs(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load vendor payments',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getPaymentsForVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading vendor payments.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Payment>> getPaymentsForWedding(String weddingId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('weddingId', isEqualTo: weddingId)
          .limit(50)
          .get();
      return _mapDocs(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load wedding payments',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getPaymentsForWedding error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading wedding payments.',
        originalError: e,
      );
    }
  }

  @override
  Future<Payment> createPayment(Payment payment) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...payment.toMap(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      final ref = await _db.collection(_collection).add(data);
      return Payment.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create payment',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createPayment error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating payment.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Payment>> getAllPayments({int limit = 100}) async {
    try {
      final snap = await _db
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((d) => Payment.fromMap(d.id, d.data())).toList();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load payments',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getAllPayments error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading payments.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updatePayment(Payment payment) async {
    try {
      final data = <String, dynamic>{
        'status': payment.status.firestoreValue,
        'method': payment.method.firestoreValue,
        'commission': payment.commission.toMap(),
        'note': payment.note,
        'receiptImageUrl': payment.receiptImageUrl,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      if (payment.completedAt != null) {
        data['completedAt'] = payment.completedAt!.toIso8601String();
      }
      await _db.collection(_collection).doc(payment.id).update(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update payment',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updatePayment error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating payment.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deletePayment(String paymentId) async {
    try {
      await _db.collection(_collection).doc(paymentId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete payment',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deletePayment error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting payment.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateStatus({
    required String paymentId,
    required PaymentStatus status,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      if (status == PaymentStatus.completed) {
        data['completedAt'] = DateTime.now().toUtc().toIso8601String();
      }
      await _db.collection(_collection).doc(paymentId).update(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update payment',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating payment.',
        originalError: e,
      );
    }
  }
}
