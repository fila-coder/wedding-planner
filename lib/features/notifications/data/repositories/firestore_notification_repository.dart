import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

/// Firestore collection: `notifications` (filtered by userId).
class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'notifications';

  FirebaseFirestore get _db {
    if (!FirebaseInitializer.isInitialized) {
      throw const ConfigurationException(
        message:
            'Firebase is not initialized. Run flutterfire configure and enable Firestore.',
      );
    }
    return _firestore ?? FirebaseFirestore.instance;
  }

  @override
  Future<List<AppNotification>> getNotifications(String userId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .limit(50)
          .get();
      final list = snap.docs
          .map((d) => AppNotification.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0))
          .compareTo(a.createdAt ?? DateTime(0)));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load notifications',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getNotifications error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading notifications.',
        originalError: e,
      );
    }
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) {
    if (!FirebaseInitializer.isInitialized) {
      return Stream.value(const <AppNotification>[]);
    }
    final db = _firestore ?? FirebaseFirestore.instance;
    return db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .limit(50)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => AppNotification.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0))
          .compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  @override
  Future<void> createNotification(AppNotification notification) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...notification.toMap(),
        'createdAt': now.toIso8601String(),
        'isRead': false,
      };
      await _db.collection(_collection).add(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create notification',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createNotification error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating notification.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await _db.collection(_collection).doc(notificationId).update({
        'isRead': true,
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to mark notification read',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('markAsRead error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating notification.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .limit(100)
          .get();
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to mark all read',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('markAllAsRead error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error marking notifications read.',
        originalError: e,
      );
    }
  }

  @override
  Future<int> unreadCount(String userId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .limit(100)
          .get();
      return snap.docs.length;
    } catch (_) {
      return 0;
    }
  }
}
