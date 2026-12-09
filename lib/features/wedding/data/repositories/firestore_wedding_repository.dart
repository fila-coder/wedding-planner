import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/wedding.dart';
import '../../domain/repositories/wedding_repository.dart';

/// Firestore implementation of [WeddingRepository].
/// Collection: `weddings`
class FirestoreWeddingRepository implements WeddingRepository {
  FirestoreWeddingRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'weddings';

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
  Future<Wedding> createWedding(Wedding wedding) async {
    try {
      final now = DateTime.now().toUtc();
      final data = wedding
          .copyWith(
            createdAt: now,
            updatedAt: now,
          )
          .toMap();

      final docRef = await _db.collection(_collection).add(data);
      return Wedding.fromMap(docRef.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create wedding',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createWedding error: $e\n$stack');
      throw UnknownException(
        message: 'An unexpected error occurred while creating the wedding.',
        originalError: e,
      );
    }
  }

  @override
  Future<Wedding?> getWeddingForOwner(String ownerId) async {
    try {
      final snapshot = await _db
          .collection(_collection)
          .where('ownerId', isEqualTo: ownerId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return Wedding.fromMap(doc.id, doc.data());
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load wedding',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getWeddingForOwner error: $e\n$stack');
      throw UnknownException(
        message: 'An unexpected error occurred while loading the wedding.',
        originalError: e,
      );
    }
  }

  @override
  Stream<Wedding?> watchWedding(String weddingId) {
    if (!FirebaseInitializer.isInitialized) {
      return Stream<Wedding?>.value(null);
    }
    final db = _firestore ?? FirebaseFirestore.instance;
    return db.collection(_collection).doc(weddingId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return Wedding.fromMap(doc.id, doc.data()!);
    });
  }
}
