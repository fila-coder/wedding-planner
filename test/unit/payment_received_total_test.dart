import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/commission_config.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_method.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_status.dart';

Payment _payment({
  required String bookingId,
  required double amount,
  required PaymentStatus status,
}) {
  return Payment(
    id: bookingId + amount.toString(),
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
  );
}

void main() {
  test('received total counts only completed payments for the booking', () {
    final list = [
      _payment(bookingId: 'b1', amount: 30000, status: PaymentStatus.completed),
      _payment(bookingId: 'b1', amount: 20000, status: PaymentStatus.completed),
      _payment(bookingId: 'b1', amount: 50000, status: PaymentStatus.pending),
      _payment(bookingId: 'b2', amount: 10000, status: PaymentStatus.completed),
    ];
    expect(Payment.receivedTotalForBooking(list, 'b1'), 50000);
    expect(Payment.receivedTotalForBooking(list, 'b2'), 10000);
    expect(Payment.receivedTotalForBooking(list, 'zzz'), 0);
  });

  test('agreed price round-trips and is null for older records', () {
    final withAgreed = _payment(
      bookingId: 'b1',
      amount: 200000,
      status: PaymentStatus.pending,
    ).copyWith(agreedPriceEtb: 100000, servicePriceEtb: 200000);
    final restored = Payment.fromMap('p1', withAgreed.toMap());
    expect(restored.agreedPriceEtb, 100000);
    expect(restored.servicePriceEtb, 200000);
    expect(restored.baseAmountEtb, 200000);

    final old = _payment(
      bookingId: 'b1',
      amount: 200000,
      status: PaymentStatus.pending,
    );
    final oldRestored = Payment.fromMap('p2', old.toMap());
    expect(oldRestored.agreedPriceEtb, isNull);
    expect(oldRestored.servicePriceEtb, isNull);
  });
}
