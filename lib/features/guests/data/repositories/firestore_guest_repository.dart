import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../../../core/utils/responder_name.dart';
import '../../domain/models/guest.dart';
import '../../domain/repositories/guest_repository.dart';

/// Guests under `weddings/{weddingId}/guests`.
class FirestoreGuestRepository implements GuestRepository {
  FirestoreGuestRepository({FirebaseFirestore? firestore})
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

  CollectionReference<Map<String, dynamic>> _guests(String weddingId) =>
      _db.collection('weddings').doc(weddingId).collection('guests');

  @override
  Future<List<Guest>> getGuests(String weddingId) async {
    try {
      final snap = await _guests(weddingId).get();
      final list =
          snap.docs.map((d) => Guest.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load guests',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getGuests error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading guests.',
        originalError: e,
      );
    }
  }

  @override
  Future<Guest> addGuest(Guest guest) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...guest.toMap(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      final ref = await _guests(guest.weddingId).add(data);
      return Guest.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to add guest',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('addGuest error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error adding guest.',
        originalError: e,
      );
    }
  }

  @override
  Future<Guest> upsertGeneralGuest(Guest guest) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {
        ...guest.toMap(),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      };
      // Same document ID for the same responder name, so a second
      // answer replaces this row instead of adding a duplicate.
      final docId = generalGuestDocId(guest.name);
      await _guests(guest.weddingId).doc(docId).set(data);
      return Guest.fromMap(docId, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to save guest answer',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('upsertGeneralGuest error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error saving guest answer.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateGuest(Guest guest) async {
    try {
      final data = {
        ...guest.toMap(),
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      await _guests(guest.weddingId).doc(guest.id).update(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update guest',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateGuest error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating guest.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteGuest({
    required String weddingId,
    required String guestId,
  }) async {
    try {
      await _guests(weddingId).doc(guestId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete guest',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deleteGuest error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting guest.',
        originalError: e,
      );
    }
  }
}
