import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../../../core/utils/responder_name.dart';
import '../../domain/models/invitation.dart';
import '../../domain/models/invitation_status.dart';
import '../../domain/models/rsvp_response.dart';
import '../../domain/repositories/invitation_repository.dart';

/// Firestore collection: `invitations` (also queryable by code).
class FirestoreInvitationRepository implements InvitationRepository {
  FirestoreInvitationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'invitations';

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
  Future<List<Invitation>> getInvitations(String weddingId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .where('weddingId', isEqualTo: weddingId)
          .limit(100)
          .get();
      final list =
          snap.docs.map((d) => Invitation.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0))
          .compareTo(a.createdAt ?? DateTime(0)));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load invitations',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getInvitations error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading invitations.',
        originalError: e,
      );
    }
  }

  @override
  Future<Invitation?> getByCode(String code) async {
    try {
      final normalized = code.trim().toUpperCase();
      final snap = await _db
          .collection(_collection)
          .where('code', isEqualTo: normalized)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      final doc = snap.docs.first;
      return Invitation.fromMap(doc.id, doc.data());
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to find invitation',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getByCode error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error finding invitation.',
        originalError: e,
      );
    }
  }

  @override
  Future<Invitation> createInvitation(Invitation invitation) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...invitation.toMap(),
        'code': invitation.code.trim().toUpperCase(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      final ref = await _db.collection(_collection).add(data);
      return Invitation.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create invitation',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createInvitation error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating invitation.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateStatus({
    required String invitationId,
    required InvitationStatus status,
    String? respondedStatus,
    String? responderName,
    int? plusOnes,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      if (respondedStatus != null) {
        data['respondedStatus'] = respondedStatus;
      }
      if (responderName != null) {
        data['responderName'] = responderName;
      }
      if (plusOnes != null) {
        data['plusOnes'] = plusOnes;
      }
      await _db.collection(_collection).doc(invitationId).update(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update invitation',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating invitation.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> addResponse(RsvpResponse response) async {
    try {
      final now = DateTime.now().toUtc();
      // Same document ID for the same responder name, so a second
      // answer from that person replaces their answer instead of
      // adding a duplicate row in the dashboard list.
      await _db
          .collection(_collection)
          .doc(response.invitationId)
          .collection('responses')
          .doc(rsvpResponseDocId(response.responderName))
          .set({
        ...response.toMap(),
        'createdAt': now.toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to save RSVP answer',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('addResponse error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error saving RSVP answer.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<RsvpResponse>> getResponses(String invitationId) async {
    try {
      final snap = await _db
          .collection(_collection)
          .doc(invitationId)
          .collection('responses')
          .limit(500)
          .get();
      final list = snap.docs
          .map((d) => RsvpResponse.fromMap(d.id, d.data()))
          .toList();
      // Sorted in Dart (not orderBy) so no composite index is needed.
      list.sort((a, b) => (a.createdAt ?? DateTime(0))
          .compareTo(b.createdAt ?? DateTime(0)));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load RSVP answers',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getResponses error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading RSVP answers.',
        originalError: e,
      );
    }
  }
}
