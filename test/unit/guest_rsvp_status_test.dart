import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_rsvp_status.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_side.dart';

void main() {
  group('GuestRsvpStatus', () {
    test('round-trip', () {
      for (final s in GuestRsvpStatus.values) {
        expect(GuestRsvpStatus.fromString(s.firestoreValue), s);
      }
    });
  });

  group('GuestSide', () {
    test('round-trip', () {
      for (final s in GuestSide.values) {
        expect(GuestSide.fromString(s.firestoreValue), s);
      }
    });
  });
}
