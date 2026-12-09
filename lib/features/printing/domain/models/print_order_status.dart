enum PrintOrderStatus {
  requested,
  accepted,
  inProgress,
  completed,
  cancelled;

  String get firestoreValue {
    switch (this) {
      case PrintOrderStatus.requested:
        return 'requested';
      case PrintOrderStatus.accepted:
        return 'accepted';
      case PrintOrderStatus.inProgress:
        return 'in_progress';
      case PrintOrderStatus.completed:
        return 'completed';
      case PrintOrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static PrintOrderStatus fromString(String? v) {
    switch (v) {
      case 'accepted':
        return PrintOrderStatus.accepted;
      case 'in_progress':
        return PrintOrderStatus.inProgress;
      case 'completed':
        return PrintOrderStatus.completed;
      case 'cancelled':
        return PrintOrderStatus.cancelled;
      case 'requested':
      default:
        return PrintOrderStatus.requested;
    }
  }
}
