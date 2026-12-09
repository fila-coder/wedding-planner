import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../bookings/domain/models/booking_status.dart';
import '../../../payments/domain/models/payment.dart';
import '../../../payments/domain/models/payment_status.dart';
import '../../domain/models/content_report.dart';
import '../../domain/models/invitation_template.dart';
import '../../domain/models/platform_config.dart';
import '../../domain/models/platform_stats.dart';
import '../../domain/repositories/admin_repository.dart';

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({FirebaseFirestore? firestore})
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

  @override
  Future<PlatformStats> getPlatformStats() async {
    try {
      final usersSnap =
          await _db.collection('users').limit(200).get();
      int couple = 0, vendorUser = 0, admin = 0;
      for (final d in usersSnap.docs) {
        final role = UserRole.fromString(d.data()['role'] as String?);
        switch (role) {
          case UserRole.couple:
            couple++;
          case UserRole.vendor:
            vendorUser++;
          case UserRole.admin:
            admin++;
        }
      }

      final vendorsSnap =
          await _db.collection('vendors').limit(200).get();
      int verified = 0;
      for (final d in vendorsSnap.docs) {
        if (d.data()['isVerified'] == true) verified++;
      }

      final bookingsSnap =
          await _db.collection('bookings').limit(200).get();
      int pendingBookings = 0;
      for (final d in bookingsSnap.docs) {
        if (d.data()['status'] == BookingStatus.pending.firestoreValue) {
          pendingBookings++;
        }
      }

      final paymentsSnap =
          await _db.collection('payments').limit(200).get();
      int completedPayments = 0;
      double earnings = 0;
      for (final d in paymentsSnap.docs) {
        final p = Payment.fromMap(d.id, d.data());
        if (p.status == PaymentStatus.completed) {
          completedPayments++;
          earnings += p.platformEarningEtb;
        }
      }

      return PlatformStats(
        userCount: usersSnap.docs.length,
        coupleCount: couple,
        vendorUserCount: vendorUser,
        adminCount: admin,
        vendorProfileCount: vendorsSnap.docs.length,
        verifiedVendorCount: verified,
        bookingCount: bookingsSnap.docs.length,
        pendingBookingCount: pendingBookings,
        paymentCount: paymentsSnap.docs.length,
        completedPaymentCount: completedPayments,
        platformEarningsEtb: earnings,
      );
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load platform stats',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getPlatformStats error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading platform stats.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<AppUser>> listUsers({int limit = 50}) async {
    try {
      final snap = await _db.collection('users').limit(limit).get();
      final list = snap.docs.map((d) {
        final data = d.data();
        return AppUser.fromMap({
          ...data,
          'uid': data['uid'] ?? d.id,
        });
      }).toList();
      list.sort((a, b) => a.email.compareTo(b.email));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to list users',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('listUsers error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error listing users.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateUserRole({
    required String uid,
    required UserRole role,
  }) async {
    try {
      await _db.collection('users').doc(uid).set(
        {
          'uid': uid,
          'role': role.firestoreValue,
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        },
        SetOptions(merge: true),
      );
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update user role',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateUserRole error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating user role.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> upsertUserProfile(AppUser user) async {
    try {
      await _db.collection('users').doc(user.uid).set(
        {
          ...user.toMap(),
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        },
        SetOptions(merge: true),
      );
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to save user profile',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('upsertUserProfile error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error saving user profile.',
        originalError: e,
      );
    }
  }

  @override
  Future<PlatformConfig> getPlatformConfig() async {
    try {
      final doc = await _db.collection('platform_config').doc('main').get();
      return PlatformConfig.fromMap(doc.data());
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load platform config',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getPlatformConfig error: $e\n$stack');
      return PlatformConfig.defaults;
    }
  }

  @override
  Future<void> savePlatformConfig(PlatformConfig config) async {
    try {
      await _db.collection('platform_config').doc('main').set(
            config.toMap(),
            SetOptions(merge: true),
          );
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to save platform config',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('savePlatformConfig error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error saving platform config.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<InvitationTemplate>> listInvitationTemplates({
    bool activeOnly = false,
  }) async {
    try {
      Query<Map<String, dynamic>> q =
          _db.collection('invitation_templates').limit(50);
      final snap = await q.get();
      var list = snap.docs
          .map((d) => InvitationTemplate.fromMap(d.id, d.data()))
          .toList();
      if (activeOnly) {
        list = list.where((t) => t.isActive).toList();
      }
      list.sort((a, b) => a.title.compareTo(b.title));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load templates',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('listInvitationTemplates error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading templates.',
        originalError: e,
      );
    }
  }

  @override
  Future<InvitationTemplate> createInvitationTemplate(
    InvitationTemplate t,
  ) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...t.toMap(),
        'createdAt': now.toIso8601String(),
      };
      final ref = await _db.collection('invitation_templates').add(data);
      return InvitationTemplate.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create template',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createInvitationTemplate error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating template.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateInvitationTemplate(InvitationTemplate t) async {
    try {
      await _db.collection('invitation_templates').doc(t.id).update(t.toMap());
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update template',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateInvitationTemplate error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating template.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteInvitationTemplate(String id) async {
    try {
      await _db.collection('invitation_templates').doc(id).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete template',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deleteInvitationTemplate error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting template.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<ContentReport>> listReports({int limit = 50}) async {
    try {
      final snap = await _db.collection('content_reports').limit(limit).get();
      final list =
          snap.docs.map((d) => ContentReport.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0))
          .compareTo(a.createdAt ?? DateTime(0)));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load reports',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('listReports error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading reports.',
        originalError: e,
      );
    }
  }

  @override
  Future<ContentReport> createReport(ContentReport report) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...report.toMap(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      final ref = await _db.collection('content_reports').add(data);
      return ContentReport.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create report',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createReport error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating report.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateReportStatus({
    required String reportId,
    required ReportStatus status,
  }) async {
    try {
      await _db.collection('content_reports').doc(reportId).update({
        'status': status.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update report',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateReportStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating report.',
        originalError: e,
      );
    }
  }
}
