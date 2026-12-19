import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/domain/models/notification_type.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../payments/domain/models/payment_method.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../data/repositories/firestore_subscription_repository.dart';
import '../../domain/models/subscription_config.dart';
import '../../domain/models/subscription_plan.dart';
import '../../domain/models/subscription_status.dart';
import '../../domain/models/vendor_subscription.dart';
import '../../domain/repositories/subscription_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return FirestoreSubscriptionRepository();
});

final subscriptionConfigProvider = FutureProvider<SubscriptionConfig>((
  ref,
) async {
  return ref.watch(subscriptionRepositoryProvider).getSubscriptionConfig();
});

/// Pending payments for the admin to approve (admin only in rules).
final pendingSubscriptionsProvider = FutureProvider<List<VendorSubscription>>((
  ref,
) async {
  return ref.watch(subscriptionRepositoryProvider).listPendingSubscriptions();
});

/// All payments for one vendor, newest first.
final vendorSubscriptionsProvider =
    FutureProvider.family<List<VendorSubscription>, String>((
      ref,
      vendorId,
    ) async {
      return ref
          .watch(subscriptionRepositoryProvider)
          .listSubscriptionsForVendor(vendorId);
    });

enum SubscriptionActionStatus { idle, loading, success, error }

class SubscriptionActionState {
  const SubscriptionActionState({
    this.status = SubscriptionActionStatus.idle,
    this.errorMessage,
  });

  final SubscriptionActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == SubscriptionActionStatus.loading;

  SubscriptionActionState copyWith({
    SubscriptionActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SubscriptionActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SubscriptionController extends Notifier<SubscriptionActionState> {
  @override
  SubscriptionActionState build() => const SubscriptionActionState();

  SubscriptionRepository get _repo => ref.read(subscriptionRepositoryProvider);

  void _invalidateAll(String vendorId) {
    ref.invalidate(pendingSubscriptionsProvider);
    ref.invalidate(vendorSubscriptionsProvider(vendorId));
    ref.invalidate(vendorsListProvider);
    ref.invalidate(vendorDetailProvider(vendorId));
    ref.invalidate(ownedVendorsProvider);
  }

  /// Submit a pending payment. The signed-in user must own the vendor.
  Future<bool> submitPayment({
    required String vendorId,
    required String vendorName,
    required SubscriptionPlan plan,
    required PaymentMethod method,
    required String transactionId,
    String? receiptUrl,
  }) async {
    state = state.copyWith(
      status: SubscriptionActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        state = state.copyWith(
          status: SubscriptionActionStatus.error,
          errorMessage: 'auth',
        );
        return false;
      }
      final vendor = await ref.read(vendorDetailProvider(vendorId).future);
      if (vendor == null || vendor.ownerId != user.uid) {
        state = state.copyWith(
          status: SubscriptionActionStatus.error,
          errorMessage: 'Only the vendor owner can submit a payment.',
        );
        return false;
      }
      final config = await ref.read(subscriptionConfigProvider.future);
      await _repo.submitSubscription(
        VendorSubscription(
          id: '',
          vendorId: vendorId,
          vendorName: vendorName,
          ownerId: user.uid,
          plan: plan,
          amountEtb: config.feeFor(plan),
          method: method,
          status: SubscriptionStatus.pending,
          transactionId: transactionId.trim(),
          receiptUrl: receiptUrl,
        ),
      );
      state = state.copyWith(status: SubscriptionActionStatus.success);
      _invalidateAll(vendorId);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: SubscriptionActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Approve a pending payment. The paid period starts now, or at
  /// the end of the vendor's existing paid period if it is still
  /// running (early renewal is not lost).
  Future<bool> approve(VendorSubscription subscription) async {
    state = state.copyWith(
      status: SubscriptionActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null || user.role != UserRole.admin) return false;
      final config = await ref.read(subscriptionConfigProvider.future);
      final approved = await _repo.approvedValidUntilByVendor();
      final now = DateTime.now().toUtc();
      final previous = approved[subscription.vendorId];
      final paidFrom =
          previous != null && previous.isAfter(now) ? previous : now;
      await _repo.approveSubscription(
        subscription: subscription,
        decidedBy: user.uid,
        paidFrom: paidFrom,
        paidUntil: config.paidUntilFor(
          paidFrom: paidFrom,
          plan: subscription.plan,
        ),
      );
      try {
        await ref
            .read(notificationControllerProvider.notifier)
            .notifyUser(
              userId: subscription.ownerId,
              type: NotificationType.system,
              title: subscription.vendorName,
              body: 'Subscription approved',
              relatedId: subscription.vendorId,
              pushRoute: '/vendor-dashboard',
            );
      } catch (_) {}
      state = state.copyWith(status: SubscriptionActionStatus.success);
      _invalidateAll(subscription.vendorId);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: SubscriptionActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> reject(VendorSubscription subscription, {String? reason}) async {
    state = state.copyWith(
      status: SubscriptionActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null || user.role != UserRole.admin) return false;
      await _repo.rejectSubscription(
        subscription: subscription,
        decidedBy: user.uid,
        reason: reason?.trim().isEmpty == true ? null : reason?.trim(),
      );
      try {
        await ref
            .read(notificationControllerProvider.notifier)
            .notifyUser(
              userId: subscription.ownerId,
              type: NotificationType.system,
              title: subscription.vendorName,
              body:
                  reason?.trim().isEmpty == false
                      ? 'Subscription not approved: ${reason!.trim()}'
                      : 'Subscription not approved',
              relatedId: subscription.vendorId,
              pushRoute: '/vendor-dashboard',
            );
      } catch (_) {}
      state = state.copyWith(status: SubscriptionActionStatus.success);
      _invalidateAll(subscription.vendorId);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: SubscriptionActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final subscriptionControllerProvider =
    NotifierProvider<SubscriptionController, SubscriptionActionState>(
      SubscriptionController.new,
    );
