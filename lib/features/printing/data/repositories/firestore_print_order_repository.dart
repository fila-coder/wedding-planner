import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/print_order.dart';
import '../../domain/models/print_order_status.dart';
import '../../domain/repositories/print_order_repository.dart';

class FirestorePrintOrderRepository implements PrintOrderRepository {
  FirestorePrintOrderRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'print_orders';

  FirebaseFirestore get _db {
    if (!FirebaseInitializer.isInitialized) {
      throw const ConfigurationException(
        message:
            'Firebase is not initialized. Run flutterfire configure and enable Firestore.',
      );
    }
    return _firestore ?? FirebaseFirestore.instance;
  }

  List<PrintOrder> _map(QuerySnapshot<Map<String, dynamic>> snap) {
    final list =
        snap.docs.map((d) => PrintOrder.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => (b.createdAt ?? DateTime(0))
        .compareTo(a.createdAt ?? DateTime(0)));
    return list;
  }

  @override
  Future<List<PrintOrder>> getOrdersForCouple(String coupleId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('coupleId', isEqualTo: coupleId)
          .limit(50)
          .get();
      return _map(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load print orders',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getOrdersForCouple error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading print orders.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<PrintOrder>> getOrdersForVendor(String vendorId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('vendorId', isEqualTo: vendorId)
          .limit(50)
          .get();
      return _map(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load vendor print orders',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getOrdersForVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading vendor print orders.',
        originalError: e,
      );
    }
  }

  @override
  Future<PrintOrder> createOrder(PrintOrder order) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...order.toMap(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      final ref = await _db.collection(_collection).add(data);
      return PrintOrder.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create print order',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createOrder error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating print order.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateStatus({
    required String orderId,
    required PrintOrderStatus status,
  }) async {
    try {
      await _db.collection(_collection).doc(orderId).update({
        'status': status.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update print order',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating print order.',
        originalError: e,
      );
    }
  }
}
