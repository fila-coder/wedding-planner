import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../domain/models/agreement_status.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_status.dart';
import '../../domain/repositories/booking_repository.dart';

/// Firestore collection: `bookings`
class FirestoreBookingRepository implements BookingRepository {
  FirestoreBookingRepository({FirebaseFirestore? firestore})
    : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'bookings';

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
  Future<Booking> createBooking(Booking booking) async {
    try {
      final now = DateTime.now().toUtc();
      final data =
          booking
              .copyWith(status: BookingStatus.pending, updatedAt: now)
              .toMap();
      data['status'] = BookingStatus.pending.firestoreValue;
      data['createdAt'] = now.toIso8601String();
      data['updatedAt'] = now.toIso8601String();
      final ref = await _db.collection(_collection).add(data);
      return Booking.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create booking',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createBooking error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating booking.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Booking>> getBookingsForCouple(String coupleId) async {
    try {
      final snap =
          await _db
              .collection(_collection)
              .where('coupleId', isEqualTo: coupleId)
              .limit(50)
              .get();
      final list =
          snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
      list.sort(
        (a, b) => (b.createdAt ?? b.requestedDate).compareTo(
          a.createdAt ?? a.requestedDate,
        ),
      );
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load bookings',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getBookingsForCouple error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading bookings.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Booking>> getBookingsForVendor(String vendorId) async {
    try {
      final snap =
          await _db
              .collection(_collection)
              .where('vendorId', isEqualTo: vendorId)
              .limit(50)
              .get();
      final list =
          snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
      list.sort(
        (a, b) => (b.createdAt ?? b.requestedDate).compareTo(
          a.createdAt ?? a.requestedDate,
        ),
      );
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load vendor bookings',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getBookingsForVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading vendor bookings.',
        originalError: e,
      );
    }
  }

  @override
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      final doc = await _db.collection(_collection).doc(bookingId).get();
      if (!doc.exists || doc.data() == null) return null;
      return Booking.fromMap(doc.id, doc.data()!);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load booking',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getBookingById error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading booking.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateAgreedPrice({
    required String bookingId,
    required double agreedPriceEtb,
  }) async {
    try {
      await _db.collection(_collection).doc(bookingId).update(<String, dynamic>{
        'agreedPriceEtb': agreedPriceEtb,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update agreed price',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateAgreedPrice error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating agreed price.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateAgreementStatus({
    required String bookingId,
    required AgreementStatus agreementStatus,
  }) async {
    try {
      await _db.collection(_collection).doc(bookingId).update(<String, dynamic>{
        'agreementStatus': agreementStatus.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update agreement',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateAgreementStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating agreement.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    String? vendorMessage,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status.firestoreValue,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };
      if (vendorMessage != null) {
        data['vendorMessage'] = vendorMessage;
      }
      await _db.collection(_collection).doc(bookingId).update(data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update booking',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateBookingStatus error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating booking.',
        originalError: e,
      );
    }
  }
}
