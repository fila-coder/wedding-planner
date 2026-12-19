import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../bookings/domain/models/booking.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../budget/presentation/providers/budget_provider.dart';
import '../../../timeline/presentation/providers/task_provider.dart';
import '../../../notifications/domain/models/notification_type.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../../admin/data/repositories/firestore_admin_repository.dart';
import '../../data/repositories/firestore_payment_repository.dart';
import '../../domain/models/commission_config.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/payment_method.dart';
import '../../domain/models/payment_status.dart';
import '../../domain/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return FirestorePaymentRepository();
});

final commissionConfigProvider = FutureProvider<CommissionConfig>((ref) async {
  try {
    final config = await FirestoreAdminRepository().getPlatformConfig();
    return config.commissionConfig;
  } catch (_) {
    return CommissionConfig.standard;
  }
});

/// Sync helper for controllers that need rates immediately.
final commissionConfigSyncProvider = Provider<CommissionConfig>((ref) {
  return ref.watch(commissionConfigProvider).valueOrNull ??
      CommissionConfig.standard;
});

final couplePaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(paymentRepositoryProvider).getPaymentsForCouple(user.uid);
});

final vendorPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.role != UserRole.vendor) return const [];
  final vendors = await ref
      .watch(vendorRepositoryProvider)
      .listVendors(const VendorFilters());
  final owned = vendors.where((v) => v.ownerId == user.uid).toList();
  if (owned.isEmpty) return const [];
  final repo = ref.watch(paymentRepositoryProvider);
  final results = <Payment>[];
  for (final v in owned) {
    results.addAll(await repo.getPaymentsForVendor(v.id));
  }
  results.sort(
    (a, b) =>
        (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
  );
  return results;
});

class PaymentTotals {
  const PaymentTotals({
    required this.baseTotal,
    required this.couplePaid,
    required this.vendorReceived,
    required this.platformEarned,
    required this.completedCount,
    required this.pendingCount,
  });

  final double baseTotal;
  final double couplePaid;
  final double vendorReceived;
  final double platformEarned;
  final int completedCount;
  final int pendingCount;
}

final couplePaymentTotalsProvider = Provider<PaymentTotals>((ref) {
  final list = ref.watch(couplePaymentsProvider).valueOrNull ?? const [];
  return _totals(list);
});

PaymentTotals _totals(List<Payment> list) {
  double base = 0, couple = 0, vendor = 0, platform = 0;
  int completed = 0, pending = 0;
  for (final p in list) {
    if (p.status == PaymentStatus.completed) {
      completed++;
      base += p.baseAmountEtb;
      couple += p.couplePaysEtb;
      vendor += p.vendorReceivesEtb;
      platform += p.platformEarningEtb;
    } else if (p.status == PaymentStatus.pending) {
      pending++;
    }
  }
  return PaymentTotals(
    baseTotal: base,
    couplePaid: couple,
    vendorReceived: vendor,
    platformEarned: platform,
    completedCount: completed,
    pendingCount: pending,
  );
}

enum PaymentActionStatus { idle, loading, success, error }

class PaymentActionState {
  const PaymentActionState({
    this.status = PaymentActionStatus.idle,
    this.errorMessage,
  });

  final PaymentActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == PaymentActionStatus.loading;

  PaymentActionState copyWith({
    PaymentActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PaymentActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PaymentController extends Notifier<PaymentActionState> {
  @override
  PaymentActionState build() => const PaymentActionState();

  PaymentRepository get _repo => ref.read(paymentRepositoryProvider);
  CommissionConfig get _config => ref.read(commissionConfigSyncProvider);

  /// Preview commission for a base amount (for UI before submit).
  ///
  /// Dormant while commission is off: no sheet calls this. It still
  /// returns the configured breakdown so the math stays testable.
  CommissionBreakdown preview(double baseAmountEtb) =>
      CommissionBreakdown.fromConfig(baseAmountEtb, _config);

  /// A couple records a payment made outside the app. The record
  /// starts as pending: it counts only after the vendor accepts it,
  /// so the same money cannot be counted twice.
  Future<bool> createPayment({
    required String vendorId,
    required String vendorName,
    required double baseAmountEtb,
    required PaymentMethod method,
    String? bookingId,
    double? agreedPriceEtb,
    double? servicePriceEtb,
    String? note,
    String? receiptImageUrl,
  }) async {
    state = state.copyWith(
      status: PaymentActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'auth',
        );
        return false;
      }
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'wedding',
        );
        return false;
      }
      if (baseAmountEtb <= 0) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'amount',
        );
        return false;
      }

      // No commission while the subscription is the vendor charge.
      final commission = CommissionBreakdown.zero(baseAmountEtb);

      await _repo.createPayment(
        Payment(
          id: '',
          weddingId: wedding.id,
          coupleId: user.uid,
          vendorId: vendorId,
          vendorName: vendorName,
          status: PaymentStatus.pending,
          method: method,
          commission: commission,
          bookingId: bookingId,
          agreedPriceEtb: agreedPriceEtb,
          servicePriceEtb: servicePriceEtb,
          note: note,
          receiptImageUrl: receiptImageUrl,
          createdByRole: 'couple',
        ),
      );

      try {
        await _notifyVendorOwner(
          vendorId: vendorId,
          vendorName: vendorName,
          body: 'Payment recorded — waiting for your confirmation',
        );
      } catch (_) {}

      state = state.copyWith(status: PaymentActionStatus.success);
      ref.invalidate(couplePaymentsProvider);
      ref.invalidate(vendorPaymentsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PaymentActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// A vendor records money already received from the couple
  /// outside the app (cash, Telebirr, bank). The record starts as
  /// pending and is tied to the booking: it counts only after the
  /// couple accepts it. Firestore rules check that the booking
  /// names this vendor and the same couple.
  ///
  /// Returns whether the record saved.
  Future<bool> recordReceivedPayment({
    required Booking booking,
    required double baseAmountEtb,
    required PaymentMethod method,
    String? note,
    String? receiptImageUrl,
    double? agreedPriceEtb,
  }) async {
    state = state.copyWith(
      status: PaymentActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null || user.role != UserRole.vendor) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'role',
        );
        return false;
      }
      if (baseAmountEtb <= 0) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'amount',
        );
        return false;
      }
      // No commission while the subscription is the vendor charge.
      final commission = CommissionBreakdown.zero(baseAmountEtb);
      await _repo.createPayment(
        Payment(
          id: '',
          weddingId: booking.weddingId,
          coupleId: booking.coupleId,
          vendorId: booking.vendorId,
          vendorName: booking.vendorName,
          status: PaymentStatus.pending,
          method: method,
          commission: commission,
          bookingId: booking.id,
          agreedPriceEtb: agreedPriceEtb,
          servicePriceEtb: booking.targetPriceEtb,
          note: note,
          receiptImageUrl: receiptImageUrl,
          createdByRole: 'vendor',
        ),
      );
      try {
        await ref
            .read(notificationControllerProvider.notifier)
            .notifyUser(
              userId: booking.coupleId,
              type: NotificationType.paymentReminder,
              title: booking.vendorName,
              body: 'Payment recorded — waiting for your confirmation',
              relatedId: booking.vendorId,
              pushRoute: '/payments',
            );
      } catch (_) {}
      // The agreed total is saved on the payment record itself
      // (see the Payment construction above). It never rewrites
      // the booking: the booking keeps its listed service price.
      state = state.copyWith(status: PaymentActionStatus.success);
      ref.invalidate(couplePaymentsProvider);
      ref.invalidate(vendorPaymentsProvider);
      ref.invalidate(vendorBookingsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PaymentActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// The other side accepts or rejects a pending payment. Only
  /// accepted payments count in totals and booking balances, and
  /// the creator can never accept their own record.
  Future<bool> respondToPayment({
    required Payment payment,
    required bool accept,
  }) async {
    state = state.copyWith(
      status: PaymentActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null || payment.status != PaymentStatus.pending) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'state',
        );
        return false;
      }
      final isCouple =
          user.role == UserRole.couple && payment.coupleId == user.uid;
      final isVendor =
          user.role == UserRole.vendor &&
          await _ownsVendor(user.uid, payment.vendorId);
      if ((isCouple && !payment.isCreatedByVendor) ||
          (isVendor && payment.isCreatedByVendor) ||
          (!isCouple && !isVendor)) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'role',
        );
        return false;
      }
      await _repo.updateStatus(
        paymentId: payment.id,
        status: accept ? PaymentStatus.completed : PaymentStatus.rejected,
      );
      try {
        if (isCouple) {
          await _notifyVendorOwner(
            vendorId: payment.vendorId,
            vendorName: payment.vendorName,
            body: accept ? 'Payment accepted' : 'Payment rejected',
          );
        } else {
          await ref
              .read(notificationControllerProvider.notifier)
              .notifyUser(
                userId: payment.coupleId,
                type: NotificationType.paymentReminder,
                title: payment.vendorName,
                body: accept ? 'Payment accepted' : 'Payment rejected',
                relatedId: payment.vendorId,
                pushRoute: '/payments',
              );
        }
      } catch (_) {}
      state = state.copyWith(status: PaymentActionStatus.success);
      ref.invalidate(couplePaymentsProvider);
      ref.invalidate(vendorPaymentsProvider);
      ref.invalidate(vendorBookingsProvider);
      // An accepted payment is spending and may check a timeline task.
      ref.invalidate(budgetSummaryProvider);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PaymentActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> _ownsVendor(String uid, String vendorId) async {
    try {
      final vendors = await ref
          .read(vendorRepositoryProvider)
          .listVendors(const VendorFilters());
      return vendors.any((v) => v.id == vendorId && v.ownerId == uid);
    } catch (_) {
      return false;
    }
  }

  Future<void> _notifyVendorOwner({
    required String vendorId,
    required String vendorName,
    required String body,
  }) async {
    final vendors = await ref
        .read(vendorRepositoryProvider)
        .listVendors(const VendorFilters());
    for (final v in vendors) {
      final ownerId = v.ownerId;
      if (v.id == vendorId && ownerId != null) {
        await ref
            .read(notificationControllerProvider.notifier)
            .notifyUser(
              userId: ownerId,
              type: NotificationType.paymentReminder,
              title: vendorName,
              body: body,
              relatedId: vendorId,
              pushRoute: '/payments',
            );
        return;
      }
    }
  }

  /// Admin fix: correct the amount (no commission is applied),
  /// method, status, or note of one record.
  Future<bool> adminUpdatePayment({
    required Payment original,
    required double baseAmountEtb,
    required PaymentMethod method,
    required PaymentStatus status,
    String? note,
  }) async {
    state = state.copyWith(
      status: PaymentActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null || user.role != UserRole.admin) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'role',
        );
        return false;
      }
      if (baseAmountEtb <= 0) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'amount',
        );
        return false;
      }
      final now = DateTime.now().toUtc();
      final updated = original.copyWith(
        status: status,
        method: method,
        commission: CommissionBreakdown.zero(baseAmountEtb),
        note: note,
        completedAt:
            status == PaymentStatus.completed
                ? (original.completedAt ?? now)
                : original.completedAt,
      );
      await _repo.updatePayment(updated);
      state = state.copyWith(status: PaymentActionStatus.success);
      ref.invalidate(adminPaymentsProvider);
      ref.invalidate(couplePaymentsProvider);
      ref.invalidate(vendorPaymentsProvider);
      ref.invalidate(vendorBookingsProvider);
      ref.invalidate(budgetSummaryProvider);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PaymentActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Admin fix: delete a wrong record for good.
  Future<bool> adminDeletePayment(String paymentId) async {
    state = state.copyWith(
      status: PaymentActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null || user.role != UserRole.admin) {
        state = state.copyWith(
          status: PaymentActionStatus.error,
          errorMessage: 'role',
        );
        return false;
      }
      await _repo.deletePayment(paymentId);
      state = state.copyWith(status: PaymentActionStatus.success);
      ref.invalidate(adminPaymentsProvider);
      ref.invalidate(couplePaymentsProvider);
      ref.invalidate(vendorPaymentsProvider);
      ref.invalidate(vendorBookingsProvider);
      ref.invalidate(budgetSummaryProvider);
      ref.invalidate(weddingTasksProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PaymentActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> cancelPayment(String paymentId) async {
    state = state.copyWith(
      status: PaymentActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.updateStatus(
        paymentId: paymentId,
        status: PaymentStatus.cancelled,
      );
      state = state.copyWith(status: PaymentActionStatus.success);
      ref.invalidate(couplePaymentsProvider);
      ref.invalidate(vendorPaymentsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PaymentActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

/// Admin only: every payment, newest first. Anyone else sees [].
final adminPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.role != UserRole.admin) return const [];
  return ref.watch(paymentRepositoryProvider).getAllPayments();
});

final paymentControllerProvider =
    NotifierProvider<PaymentController, PaymentActionState>(
      PaymentController.new,
    );
