/// Status of one vendor subscription payment.
///
/// A vendor submits a payment and it stays `pending` until an admin
/// approves or rejects it. Only an approved payment extends the
/// vendor's listing. A rejected payment never extends it, and the
/// vendor may submit again.
enum SubscriptionStatus {
  pending,
  approved,
  rejected;

  String get firestoreValue {
    switch (this) {
      case SubscriptionStatus.pending:
        return 'pending';
      case SubscriptionStatus.approved:
        return 'approved';
      case SubscriptionStatus.rejected:
        return 'rejected';
    }
  }

  static SubscriptionStatus fromString(String? value) {
    switch (value) {
      case 'approved':
        return SubscriptionStatus.approved;
      case 'rejected':
        return SubscriptionStatus.rejected;
      case 'pending':
      default:
        return SubscriptionStatus.pending;
    }
  }
}
