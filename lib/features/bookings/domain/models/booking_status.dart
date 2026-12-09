/// Explicit booking lifecycle statuses — do not use free-form strings in UI logic.
enum BookingStatus {
  pending,
  accepted,
  rejected,
  cancelled,
  completed;

  /// Whether a booking in this status unlocks the vendor's phone
  /// number and email for the couple: requested, accepted, or
  /// completed. A rejected or cancelled booking does not.
  bool get unlocksContact {
    switch (this) {
      case BookingStatus.pending:
      case BookingStatus.accepted:
      case BookingStatus.completed:
        return true;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return false;
    }
  }

  /// Whether the booking is settled: the vendor accepted it, or it
  /// is completed. A pending request is not settled yet.
  bool get isSettled {
    switch (this) {
      case BookingStatus.accepted:
      case BookingStatus.completed:
        return true;
      case BookingStatus.pending:
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return false;
    }
  }

  String get firestoreValue {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.accepted:
        return 'accepted';
      case BookingStatus.rejected:
        return 'rejected';
      case BookingStatus.cancelled:
        return 'cancelled';
      case BookingStatus.completed:
        return 'completed';
    }
  }

  static BookingStatus fromString(String? value) {
    switch (value) {
      case 'accepted':
        return BookingStatus.accepted;
      case 'rejected':
        return BookingStatus.rejected;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'completed':
        return BookingStatus.completed;
      case 'pending':
      default:
        return BookingStatus.pending;
    }
  }
}
