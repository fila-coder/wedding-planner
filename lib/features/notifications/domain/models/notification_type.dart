/// Explicit notification categories — extensible for future modules.
enum NotificationType {
  bookingUpdate,
  paymentReminder,
  taskDeadline,
  rsvpUpdate,
  vendorMessage,
  system;

  String get firestoreValue {
    switch (this) {
      case NotificationType.bookingUpdate:
        return 'booking_update';
      case NotificationType.paymentReminder:
        return 'payment_reminder';
      case NotificationType.taskDeadline:
        return 'task_deadline';
      case NotificationType.rsvpUpdate:
        return 'rsvp_update';
      case NotificationType.vendorMessage:
        return 'vendor_message';
      case NotificationType.system:
        return 'system';
    }
  }

  static NotificationType fromString(String? value) {
    switch (value) {
      case 'booking_update':
        return NotificationType.bookingUpdate;
      case 'payment_reminder':
        return NotificationType.paymentReminder;
      case 'task_deadline':
        return NotificationType.taskDeadline;
      case 'rsvp_update':
        return NotificationType.rsvpUpdate;
      case 'vendor_message':
        return NotificationType.vendorMessage;
      case 'system':
      default:
        return NotificationType.system;
    }
  }
}
