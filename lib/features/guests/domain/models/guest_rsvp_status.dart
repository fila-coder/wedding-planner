/// Attendance / RSVP tracking for a guest.
/// Full public RSVP flow is Module 12; this field is the data foundation.
enum GuestRsvpStatus {
  pending,
  attending,
  declined,
  maybe;

  String get firestoreValue {
    switch (this) {
      case GuestRsvpStatus.pending:
        return 'pending';
      case GuestRsvpStatus.attending:
        return 'attending';
      case GuestRsvpStatus.declined:
        return 'declined';
      case GuestRsvpStatus.maybe:
        return 'maybe';
    }
  }

  static GuestRsvpStatus fromString(String? value) {
    switch (value) {
      case 'attending':
        return GuestRsvpStatus.attending;
      case 'declined':
        return GuestRsvpStatus.declined;
      case 'maybe':
        return GuestRsvpStatus.maybe;
      case 'pending':
      default:
        return GuestRsvpStatus.pending;
    }
  }
}
