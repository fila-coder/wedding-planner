import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_booking_repository.dart';
import '../../../notifications/domain/models/notification_type.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../domain/models/agreement_status.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_status.dart';
import '../../domain/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return FirestoreBookingRepository();
});

/// Bookings for the signed-in couple.
final coupleBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(bookingRepositoryProvider).getBookingsForCouple(user.uid);
});

/// Bookings for vendors owned by the signed-in vendor user.
final vendorBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.role != UserRole.vendor) return const [];

  // Load bookings for all vendors owned by this user (ownerId match).
  // For simplicity: query by first owned vendor from marketplace is heavy;
  // instead, vendors list filtered client-side is deferred — use vendorId
  // from vendor docs where ownerId == uid.
  final repo = ref.watch(vendorRepositoryProvider);
  final all = await repo.listVendors(const VendorFilters());
  final owned = all.where((v) => v.ownerId == user.uid).toList();
  if (owned.isEmpty) return const [];

  final bookingRepo = ref.watch(bookingRepositoryProvider);
  final results = <Booking>[];
  for (final v in owned) {
    results.addAll(await bookingRepo.getBookingsForVendor(v.id));
  }
  results.sort(
    (a, b) => (b.createdAt ?? b.requestedDate).compareTo(
      a.createdAt ?? a.requestedDate,
    ),
  );
  return results;
});

enum BookingActionStatus { idle, loading, success, error }

class BookingActionState {
  const BookingActionState({
    this.status = BookingActionStatus.idle,
    this.errorMessage,
  });

  final BookingActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == BookingActionStatus.loading;

  BookingActionState copyWith({
    BookingActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BookingActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class BookingController extends Notifier<BookingActionState> {
  @override
  BookingActionState build() => const BookingActionState();

  BookingRepository get _repo => ref.read(bookingRepositoryProvider);

  Future<bool> submitBooking({
    required String vendorId,
    required String vendorName,
    required DateTime requestedDate,
    String? requestedTime,
    String? serviceId,
    String? serviceName,
    String? packageId,
    String? packageName,
    double? priceEtb,
    bool isFree = false,
    String? notes,
  }) async {
    state = state.copyWith(
      status: BookingActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw const AuthenticationException(message: 'Sign in required');
      }
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) {
        throw const ValidationException(
          message: 'Create a wedding profile before booking.',
        );
      }

      final names =
          <String>[
            wedding.brideName.trim(),
            wedding.groomName.trim(),
          ].where((n) => n.isNotEmpty).toList();

      await _repo.createBooking(
        Booking(
          id: '',
          weddingId: wedding.id,
          coupleId: user.uid,
          vendorId: vendorId,
          vendorName: vendorName,
          coupleName: names.isEmpty ? null : names.join(' & '),
          status: BookingStatus.pending,
          requestedDate: requestedDate,
          requestedTime: requestedTime,
          serviceId: serviceId,
          serviceName: serviceName,
          packageId: packageId,
          packageName: packageName,
          priceEtb: isFree ? null : priceEtb,
          isFree: isFree,
          notes: notes,
        ),
      );

      try {
        await ref
            .read(notificationControllerProvider.notifier)
            .notifyUser(
              userId: user.uid,
              type: NotificationType.bookingUpdate,
              title: vendorName,
              body: 'Booking request submitted',
              relatedId: vendorId,
            );
      } catch (_) {}

      // Tell the vendor owner a request arrived (in-app + push).
      try {
        final vendors = await ref
            .read(vendorRepositoryProvider)
            .listVendors(const VendorFilters());
        for (final v in vendors) {
          final ownerId = v.ownerId;
          if (v.id == vendorId && ownerId != null && ownerId != user.uid) {
            await ref
                .read(notificationControllerProvider.notifier)
                .notifyUser(
                  userId: ownerId,
                  type: NotificationType.bookingUpdate,
                  title: names.isEmpty ? vendorName : names.join(' & '),
                  body: 'New booking request',
                  relatedId: vendorId,
                  pushRoute: '/vendor-bookings',
                );
            break;
          }
        }
      } catch (_) {}

      state = state.copyWith(status: BookingActionStatus.success);
      ref.invalidate(coupleBookingsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BookingActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateStatus({
    required String bookingId,
    required BookingStatus status,
    String? vendorMessage,
  }) async {
    state = state.copyWith(
      status: BookingActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.updateBookingStatus(
        bookingId: bookingId,
        status: status,
        vendorMessage: vendorMessage,
      );

      // Notify the couple of status changes (in-app).
      try {
        final booking = await _repo.getBookingById(bookingId);
        if (booking != null) {
          await ref
              .read(notificationControllerProvider.notifier)
              .notifyUser(
                userId: booking.coupleId,
                type: NotificationType.bookingUpdate,
                title: booking.vendorName,
                body:
                    status == BookingStatus.accepted
                        ? 'Booking accepted'
                        : status == BookingStatus.rejected
                        ? 'Booking rejected'
                        : 'Booking status: ${status.firestoreValue}',
                relatedId: bookingId,
                pushRoute: '/bookings',
              );
        }
      } catch (_) {}

      state = state.copyWith(status: BookingActionStatus.success);
      ref.invalidate(coupleBookingsProvider);
      ref.invalidate(vendorBookingsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BookingActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Saves the couple's agreed / not-agreed choice after the visit.
  /// No notification is sent to the vendor. Both booking lists are
  /// refreshed so the choice shows on the couple and vendor cards.
  Future<bool> setAgreementStatus({
    required String bookingId,
    required AgreementStatus agreementStatus,
  }) async {
    state = state.copyWith(
      status: BookingActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.updateAgreementStatus(
        bookingId: bookingId,
        agreementStatus: agreementStatus,
      );
      state = state.copyWith(status: BookingActionStatus.success);
      ref.invalidate(coupleBookingsProvider);
      ref.invalidate(vendorBookingsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BookingActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> cancelBooking(String bookingId) async {
    return updateStatus(bookingId: bookingId, status: BookingStatus.cancelled);
  }
}

final bookingControllerProvider =
    NotifierProvider<BookingController, BookingActionState>(
      BookingController.new,
    );
