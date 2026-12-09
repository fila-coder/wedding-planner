import '../models/subscription_config.dart';
import '../models/vendor_subscription.dart';

abstract class SubscriptionRepository {
  /// Live subscription settings from `platform_config/subscription`,
  /// or the approved defaults when the document does not exist yet.
  Future<SubscriptionConfig> getSubscriptionConfig();

  /// Submit a pending subscription payment for [subscription.vendorId].
  /// The caller must already own that vendor profile.
  Future<VendorSubscription> submitSubscription(
    VendorSubscription subscription,
  );

  /// Pending payments, newest first (admin only in Firestore rules).
  Future<List<VendorSubscription>> listPendingSubscriptions();

  /// All payments for one vendor, newest first (owner/admin only).
  Future<List<VendorSubscription>> listSubscriptionsForVendor(
    String vendorId,
  );

  /// Latest approved paid-until date per vendor, from approved
  /// payments only. Used to decide marketplace listing.
  Future<Map<String, DateTime>> approvedValidUntilByVendor();

  /// Approve a pending payment: set its paid period and mark it
  /// approved. The paid period starts at [paidFrom] (the later of
  /// now and the vendor's previous paid-until date) and is computed
  /// by the caller from [SubscriptionConfig].
  Future<void> approveSubscription({
    required VendorSubscription subscription,
    required String decidedBy,
    required DateTime paidFrom,
    required DateTime paidUntil,
  });

  /// Reject a pending payment. The vendor may submit again.
  Future<void> rejectSubscription({
    required VendorSubscription subscription,
    required String decidedBy,
    String? reason,
  });
}
