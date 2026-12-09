import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking_status.dart';

void main() {
  test('pending, accepted and completed unlock contact', () {
    expect(BookingStatus.pending.unlocksContact, isTrue);
    expect(BookingStatus.accepted.unlocksContact, isTrue);
    expect(BookingStatus.completed.unlocksContact, isTrue);
  });

  test('accepted and completed are settled, pending is not', () {
    expect(BookingStatus.accepted.isSettled, isTrue);
    expect(BookingStatus.completed.isSettled, isTrue);
    expect(BookingStatus.pending.isSettled, isFalse);
    expect(BookingStatus.rejected.isSettled, isFalse);
    expect(BookingStatus.cancelled.isSettled, isFalse);
  });

  test('rejected and cancelled do not unlock contact', () {
    expect(BookingStatus.rejected.unlocksContact, isFalse);
    expect(BookingStatus.cancelled.unlocksContact, isFalse);
  });
}
