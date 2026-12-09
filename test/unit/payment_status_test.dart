import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_status.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking_status.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation_status.dart';

void main() {
  test('PaymentStatus round-trip', () {
    for (final s in PaymentStatus.values) {
      expect(PaymentStatus.fromString(s.firestoreValue), s);
    }
  });

  test('BookingStatus round-trip', () {
    for (final s in BookingStatus.values) {
      expect(BookingStatus.fromString(s.firestoreValue), s);
    }
  });

  test('InvitationStatus round-trip', () {
    for (final s in InvitationStatus.values) {
      expect(InvitationStatus.fromString(s.firestoreValue), s);
    }
  });
}
