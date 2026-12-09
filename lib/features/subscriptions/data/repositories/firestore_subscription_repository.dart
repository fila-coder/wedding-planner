import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/subscription_config.dart';
import '../../domain/models/subscription_status.dart';
import '../../domain/models/vendor_subscription.dart';
import '../../domain/repositories/subscription_repository.dart';

/// Firestore collections: `vendor_subscriptions` and
/// `platform_config/subscription`.
///
/// Listing visibility is decided from approved payments only, so a
/// vendor can never extend their own listing by writing a document:
/// Firestore rules allow only admins to change a payment's status.
class FirestoreSubscriptionRepository implements SubscriptionRepository {
  FirestoreSubscriptionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'vendor_subscriptions';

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
  Future<SubscriptionConfig> getSubscriptionConfig() async {
    try {
      final doc =
          await _db.collection('platform_config').doc('subscription').get();
      return SubscriptionConfig.fromMap(doc.data());
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load subscription settings',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getSubscriptionConfig error: $e\n$stack');
      return SubscriptionConfig.defaults;
    }
  }

  @override
  Future<VendorSubscription> submitSubscription(
    VendorSubscription subscription,
  ) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...subscription.toMap(),
        'status': SubscriptionStatus.pending.firestoreValue,
        'submittedAt': now.toIso8601String(),
        'decidedBy': null,
        'decidedAt': null,
        'paidFrom': null,
        'paidUntil': null,
      };
      final ref = await _db.collection(_collection).add(data);
      return VendorSubscription.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to submit subscription payment',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('submitSubscription error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error submitting subscription payment.',
        originalError: e,
      );
    }
  }

  List<VendorSubscription> _mapDocs(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final list =
        snap.docs.map((d) => VendorSubscription.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => (b.submittedAt ?? DateTime(0))
        .compareTo(a.submittedAt ?? DateTime(0)));
    return list;
  }

  @override
  Future<List<VendorSubscription>> listPendingSubscriptions() async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('status', isEqualTo: SubscriptionStatus.pending.firestoreValue)
          .limit(50)
          .get();
      return _mapDocs(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load pending subscriptions',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('listPendingSubscriptions error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading pending subscriptions.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<VendorSubscription>> listSubscriptionsForVendor(
    String vendorId,
  ) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('vendorId', isEqualTo: vendorId)
          .limit(20)
          .get();
      return _mapDocs(snap);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load vendor subscriptions',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('listSubscriptionsForVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading vendor subscriptions.',
        originalError: e,
      );
    }
  }

  @override
  Future<Map<String, DateTime>> approvedValidUntilByVendor() async {
    try {
      final snap = await _db
          .collection(_collection)
          .where(
            'status',
            isEqualTo: SubscriptionStatus.approved.firestoreValue,
          )
          .limit(200)
          .get();
      final result = <String, DateTime>{};
      for (final doc in snap.docs) {
        final sub = VendorSubscription.fromMap(doc.id, doc.data());
        final until = sub.paidUntil;
        if (until == null) continue;
        final existing = result[sub.vendorId];
        if (existing == null || until.isAfter(existing)) {
          result[sub.vendorId] = until;
        }
      }
      return result;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load approved subscriptions',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('approvedValidUntilByVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading approved subscriptions.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> approveSubscription({
    required VendorSubscription subscription,
    required String decidedBy,
    required DateTime paidFrom,
    required DateTime paidUntil,
  }) async {
    try {
      await _db.collection(_collection).doc(subscription.id).update({
        'status': SubscriptionStatus.approved.firestoreValue,
        'decidedBy': decidedBy,
        'decidedAt': DateTime.now().toUtc().toIso8601String(),
        'paidFrom': paidFrom.toIso8601String(),
        'paidUntil': paidUntil.toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to approve subscription',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('approveSubscription error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error approving subscription.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> rejectSubscription({
    required VendorSubscription subscription,
    required String decidedBy,
    String? reason,
  }) async {
    try {
      await _db.collection(_collection).doc(subscription.id).update({
        'status': SubscriptionStatus.rejected.firestoreValue,
        'decidedBy': decidedBy,
        'decidedAt': DateTime.now().toUtc().toIso8601String(),
        'rejectionReason': reason,
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to reject subscription',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('rejectSubscription error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error rejecting subscription.',
        originalError: e,
      );
    }
  }
}
