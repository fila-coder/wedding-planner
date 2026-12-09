/// Vendor subscription plan: monthly or annual.
///
/// Both plans are paid manually to Erkab (Telebirr / bank transfer)
/// and approved by an admin. The gateway (Chapa) flow later reuses
/// the same plans and prices.
enum SubscriptionPlan {
  monthly,
  annual;

  String get firestoreValue {
    switch (this) {
      case SubscriptionPlan.monthly:
        return 'monthly';
      case SubscriptionPlan.annual:
        return 'annual';
    }
  }

  static SubscriptionPlan fromString(String? value) {
    switch (value) {
      case 'annual':
        return SubscriptionPlan.annual;
      case 'monthly':
      default:
        return SubscriptionPlan.monthly;
    }
  }

  /// Calendar months covered by one approved payment.
  int get durationMonths {
    switch (this) {
      case SubscriptionPlan.monthly:
        return 1;
      case SubscriptionPlan.annual:
        return 12;
    }
  }

  String get label {
    switch (this) {
      case SubscriptionPlan.monthly:
        return 'Monthly / ወርሃዊ';
      case SubscriptionPlan.annual:
        return 'Annual / ዓመታዊ';
    }
  }
}
