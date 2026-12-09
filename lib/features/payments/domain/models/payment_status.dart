enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
  cancelled,
  rejected;

  String get firestoreValue {
    switch (this) {
      case PaymentStatus.pending:
        return 'pending';
      case PaymentStatus.completed:
        return 'completed';
      case PaymentStatus.failed:
        return 'failed';
      case PaymentStatus.refunded:
        return 'refunded';
      case PaymentStatus.cancelled:
        return 'cancelled';
      case PaymentStatus.rejected:
        return 'rejected';
    }
  }

  static PaymentStatus fromString(String? value) {
    switch (value) {
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      case 'refunded':
        return PaymentStatus.refunded;
      case 'cancelled':
        return PaymentStatus.cancelled;
      case 'rejected':
        return PaymentStatus.rejected;
      case 'pending':
      default:
        return PaymentStatus.pending;
    }
  }
}
