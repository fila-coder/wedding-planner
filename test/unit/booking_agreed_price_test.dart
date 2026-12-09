import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking_status.dart';

Booking _booking({double? price, double? agreed}) => Booking(
  id: 'b1',
  weddingId: 'w1',
  coupleId: 'c1',
  vendorId: 'v1',
  vendorName: 'Tsega Decor',
  status: BookingStatus.pending,
  requestedDate: DateTime(2027, 1, 12),
  priceEtb: price,
  agreedPriceEtb: agreed,
);

void main() {
  test('booking price stays the listed fee when an agreed price exists', () {
    // The agreed price is saved on the payment record only and never
    // rewrites the booking: the booking always shows the listed fee.
    final booking = _booking(price: 90000, agreed: 80000);
    expect(booking.agreedPriceEtb, 80000);
    expect(booking.targetPriceEtb, 90000);
  });

  test('old bookings fall back to the listed fee', () {
    expect(_booking(price: 90000).targetPriceEtb, 90000);
    expect(_booking().targetPriceEtb, isNull);
  });

  test('agreed price round-trips through toMap/fromMap', () {
    final restored = Booking.fromMap(
      'b1',
      _booking(price: 90000, agreed: 80000).toMap(),
    );
    expect(restored.agreedPriceEtb, 80000);
    expect(restored.targetPriceEtb, 90000);
  });
}
