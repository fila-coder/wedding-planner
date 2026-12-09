import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking_status.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/commission_config.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_method.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_status.dart';

Payment _payment({
  required String bookingId,
  required double amount,
  required PaymentStatus status,
  String createdByRole = 'couple',
}) {
  return Payment(
    id: 'pay123456',
    weddingId: 'w1',
    coupleId: 'c1',
    vendorId: 'v1',
    vendorName: 'Vendor',
    status: status,
    method: PaymentMethod.cash,
    commission: CommissionBreakdown.fromConfig(
      amount,
      CommissionConfig.standard,
    ),
    bookingId: bookingId,
    createdByRole: createdByRole,
  );
}

void main() {
  test('rejected status round-trips through its string value', () {
    expect(PaymentStatus.fromString('rejected'), PaymentStatus.rejected);
    expect(PaymentStatus.rejected.firestoreValue, 'rejected');
  });

  test('payment keeps receipt photo and creator, defaults to couple', () {
    final p = _payment(
      bookingId: 'b1',
      amount: 80000,
      status: PaymentStatus.pending,
      createdByRole: 'vendor',
    );
    final restored = Payment.fromMap(
      'pay123456',
      p.toMap()..['receiptImageUrl'] = 'https://example.test/r.jpg',
    );
    expect(restored.isCreatedByVendor, isTrue);
    expect(restored.receiptImageUrl, 'https://example.test/r.jpg');
    expect(restored.shortId, 'PAY123');

    final old = Payment.fromMap('old1', _payment(
      bookingId: 'b1',
      amount: 100,
      status: PaymentStatus.pending,
    ).toMap()..remove('createdByRole'));
    expect(old.createdByRole, 'couple');
    expect(old.isCreatedByVendor, isFalse);
  });

  test('only completed payments count toward a booking balance', () {
    final list = [
      _payment(bookingId: 'b1', amount: 20000, status: PaymentStatus.completed),
      _payment(bookingId: 'b1', amount: 50000, status: PaymentStatus.pending),
      _payment(bookingId: 'b1', amount: 10000, status: PaymentStatus.rejected),
    ];
    expect(Payment.receivedTotalForBooking(list, 'b1'), 20000);
  });

  test('booking keeps the couple name for the vendor', () {
    final b = Booking(
      id: 'bk1',
      weddingId: 'w1',
      coupleId: 'c1',
      vendorId: 'v1',
      vendorName: 'Tsega Decor',
      coupleName: 'Samrawit & Sebebe',
      status: BookingStatus.accepted,
      requestedDate: DateTime.utc(2027, 1, 12),
      priceEtb: 80000,
    );
    final restored = Booking.fromMap('bk1', b.toMap());
    expect(restored.coupleName, 'Samrawit & Sebebe');
    expect(restored.copyWith().coupleName, 'Samrawit & Sebebe');
  });
}
