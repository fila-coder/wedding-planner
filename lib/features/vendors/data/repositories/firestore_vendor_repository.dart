import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/firebase_initializer.dart';
import '../../../subscriptions/domain/models/subscription_config.dart';
import '../../../subscriptions/domain/models/subscription_status.dart';
import '../../domain/models/vendor.dart';
import '../../domain/models/vendor_package.dart';
import '../../domain/models/vendor_service.dart';
import '../../domain/repositories/vendor_repository.dart';

/// Firestore: `vendors`, `vendors/{id}/services`, `vendors/{id}/packages`.
class FirestoreVendorRepository implements VendorRepository {
  FirestoreVendorRepository({FirebaseFirestore? firestore})
    : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String _collection = 'vendors';

  FirebaseFirestore get _db {
    if (!FirebaseInitializer.isInitialized) {
      throw const ConfigurationException(
        message:
            'Firebase is not initialized. Run flutterfire configure and enable Firestore.',
      );
    }
    return _firestore ?? FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _services(String vendorId) =>
      _db.collection(_collection).doc(vendorId).collection('services');

  CollectionReference<Map<String, dynamic>> _packages(String vendorId) =>
      _db.collection(_collection).doc(vendorId).collection('packages');

  /// Subscription settings, or the approved defaults when the
  /// document does not exist yet (before Fili sets payment details
  /// in the Console) or the rules for it are not published yet.
  Future<SubscriptionConfig> _subscriptionConfig() async {
    try {
      final doc =
          await _db.collection('platform_config').doc('subscription').get();
      return SubscriptionConfig.fromMap(doc.data());
    } catch (_) {
      return SubscriptionConfig.defaults;
    }
  }

  /// Latest approved paid-until date per vendor. Only approved
  /// payments count, so a vendor cannot list themselves by writing
  /// a document. Empty on any error, so the marketplace never goes
  /// blank just because the new rules are not published yet.
  Future<Map<String, DateTime>> _approvedValidUntil() async {
    try {
      final snap =
          await _db
              .collection('vendor_subscriptions')
              .where(
                'status',
                isEqualTo: SubscriptionStatus.approved.firestoreValue,
              )
              .limit(200)
              .get();
      final result = <String, DateTime>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        final until =
            data['paidUntil'] != null
                ? DateTime.tryParse(data['paidUntil'].toString())
                : null;
        final vendorId = data['vendorId'] as String?;
        if (until == null || vendorId == null) continue;
        final existing = result[vendorId];
        if (existing == null || until.isAfter(existing)) {
          result[vendorId] = until;
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  /// Attach listing fields to [vendors] from the trial / paid
  /// periods. When [filterUnlisted] is true, expired vendors are
  /// removed (marketplace); owners/admins keep them, with the
  /// fields set for the status display.
  Future<List<Vendor>> _withListing(
    List<Vendor> vendors, {
    required bool filterUnlisted,
  }) async {
    if (vendors.isEmpty) return vendors;
    final config = await _subscriptionConfig();
    final approved = await _approvedValidUntil();
    final now = DateTime.now().toUtc();
    final annotated =
        vendors
            .map(
              (v) => v.copyWith(
                subscriptionValidUntil: approved[v.id],
                isListed: config.isListed(
                  createdAt: v.createdAt,
                  validUntil: approved[v.id],
                  now: now,
                ),
              ),
            )
            .toList();
    if (!filterUnlisted) return annotated;
    return annotated.where((v) => v.isListed).toList();
  }

  @override
  Future<List<Vendor>> listVendors(VendorFilters filters) async {
    try {
      Query<Map<String, dynamic>> query = _db.collection(_collection);

      if (filters.category != null) {
        query = query.where(
          'category',
          isEqualTo: filters.category!.firestoreValue,
        );
      }
      if (filters.city != null &&
          filters.city!.isNotEmpty &&
          filters.city != 'Other') {
        query = query.where('city', isEqualTo: filters.city);
      }

      QuerySnapshot<Map<String, dynamic>> snap;
      try {
        snap = await query.orderBy('businessName').limit(100).get();
      } on FirebaseException catch (e) {
        if (e.code == 'failed-precondition') {
          snap = await query.limit(100).get();
        } else {
          rethrow;
        }
      }

      var vendors =
          snap.docs.map((d) => Vendor.fromMap(d.id, d.data())).toList();

      final q = filters.searchQuery?.trim().toLowerCase();
      if (q != null && q.isNotEmpty) {
        vendors =
            vendors
                .where(
                  (v) =>
                      v.businessName.toLowerCase().contains(q) ||
                      (v.description?.toLowerCase().contains(q) ?? false) ||
                      v.city.toLowerCase().contains(q),
                )
                .toList();
      }
      vendors.sort((a, b) => a.businessName.compareTo(b.businessName));
      return await _withListing(
        vendors,
        filterUnlisted: !filters.includeUnlisted,
      );
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load vendors',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('listVendors error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading vendors.',
        originalError: e,
      );
    }
  }

  @override
  Future<Vendor?> getVendorById(String vendorId) async {
    try {
      final doc = await _db.collection(_collection).doc(vendorId).get();
      if (!doc.exists || doc.data() == null) return null;
      final vendor = Vendor.fromMap(doc.id, doc.data()!);
      final annotated = await _withListing([vendor], filterUnlisted: false);
      return annotated.first;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load vendor',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getVendorById error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading vendor.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<VendorService>> getServices(String vendorId) async {
    try {
      final snap = await _services(vendorId).get();
      final list =
          snap.docs
              .map((d) => VendorService.fromMap(d.id, d.data()))
              .where((s) => s.isActive)
              .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load services',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getServices error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading services.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<VendorPackage>> getPackages(String vendorId) async {
    try {
      final snap = await _packages(vendorId).get();
      final list =
          snap.docs
              .map((d) => VendorPackage.fromMap(d.id, d.data()))
              .where((p) => p.isActive)
              .toList();
      list.sort((a, b) => a.priceEtb.compareTo(b.priceEtb));
      return list;
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load packages',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getPackages error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading packages.',
        originalError: e,
      );
    }
  }

  @override
  Future<VendorService> addService(VendorService service) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {...service.toMap(), 'createdAt': now.toIso8601String()};
      final ref = await _services(service.vendorId).add(data);
      return VendorService.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to add service',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('addService error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error adding service.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteService(String vendorId, String serviceId) async {
    try {
      await _services(vendorId).doc(serviceId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete service',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deleteService error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting service.',
        originalError: e,
      );
    }
  }

  @override
  Future<VendorPackage> addPackage(VendorPackage package) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {...package.toMap(), 'createdAt': now.toIso8601String()};
      final ref = await _packages(package.vendorId).add(data);
      return VendorPackage.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to add package',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('addPackage error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error adding package.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deletePackage(String vendorId, String packageId) async {
    try {
      await _packages(vendorId).doc(packageId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete package',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deletePackage error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting package.',
        originalError: e,
      );
    }
  }

  @override
  Future<Vendor> createVendor(Vendor vendor) async {
    try {
      final now = DateTime.now().toUtc();
      final data = {...vendor.toMap(), 'createdAt': now.toIso8601String()};
      final ref = await _db.collection(_collection).add(data);
      return Vendor.fromMap(ref.id, data);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to create vendor',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('createVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error creating vendor.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateVendor(Vendor vendor) async {
    try {
      await _db.collection(_collection).doc(vendor.id).update(vendor.toMap());
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update vendor',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('updateVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating vendor.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteVendor(String vendorId) async {
    try {
      // Delete subcollections services & packages first (best effort)
      final services = await _services(vendorId).get();
      for (final d in services.docs) {
        await d.reference.delete();
      }
      final packages = await _packages(vendorId).get();
      for (final d in packages.docs) {
        await d.reference.delete();
      }
      await _db.collection(_collection).doc(vendorId).delete();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to delete vendor',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('deleteVendor error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error deleting vendor.',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Vendor>> getVendorsByOwner(String ownerId) async {
    try {
      final snap =
          await _db
              .collection(_collection)
              .where('ownerId', isEqualTo: ownerId)
              .limit(20)
              .get();
      final list =
          snap.docs.map((d) => Vendor.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => a.businessName.compareTo(b.businessName));
      // Owners always see their own profiles, listed or not, so they
      // can pay and get listed again.
      return await _withListing(list, filterUnlisted: false);
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to load owned vendors',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('getVendorsByOwner error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error loading owned vendors.',
        originalError: e,
      );
    }
  }

  @override
  Future<void> setVendorVerified({
    required String vendorId,
    required bool isVerified,
  }) async {
    try {
      await _db.collection(_collection).doc(vendorId).update({
        'isVerified': isVerified,
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(
        message: e.message ?? 'Failed to update vendor verification',
        code: e.code,
        originalError: e,
      );
    } catch (e, stack) {
      debugPrint('setVendorVerified error: $e\n$stack');
      throw UnknownException(
        message: 'Unexpected error updating vendor verification.',
        originalError: e,
      );
    }
  }
}
