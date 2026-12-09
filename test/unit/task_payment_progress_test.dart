import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/core/utils/vendor_category_mapping.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/commission_config.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_method.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_status.dart';
import 'package:wedding_planner_ethiopia/features/timeline/domain/models/task_category.dart';
import 'package:wedding_planner_ethiopia/features/timeline/domain/models/task_status.dart';
import 'package:wedding_planner_ethiopia/features/timeline/presentation/providers/task_provider.dart';
import 'package:wedding_planner_ethiopia/features/vendors/domain/models/vendor_category.dart';

Payment _payment({
  required String bookingId,
  required double amount,
  double? agreed,
}) {
  return Payment(
    id: bookingId + amount.toString(),
    weddingId: 'w1',
    coupleId: 'c1',
    vendorId: 'v1',
    vendorName: 'Vendor',
    status: PaymentStatus.completed,
    method: PaymentMethod.cash,
    commission: CommissionBreakdown.fromConfig(
      amount,
      CommissionConfig.standard,
    ),
    bookingId: bookingId,
    agreedPriceEtb: agreed,
  );
}

void main() {
  test('agreed price is the total a booking is measured against', () {
    // Newest first: the agreed 100,000 on a 200,000 listed service.
    final payments = [
      _payment(bookingId: 'b1', amount: 100000, agreed: 100000),
    ];
    expect(
      bookingPaymentTarget(
        acceptedPayments: payments,
        bookingId: 'b1',
        listedPrice: 200000,
      ),
      100000,
    );
    // Paid in full against the agreed total, so the task is done.
    expect(
      paymentTaskStatus(
        received: 100000,
        target: bookingPaymentTarget(
          acceptedPayments: payments,
          bookingId: 'b1',
          listedPrice: 200000,
        ),
        current: TaskStatus.todo,
      ),
      TaskStatus.done,
    );
  });

  test('half of the agreed price is half, not full', () {
    final payments = [
      _payment(bookingId: 'b1', amount: 50000, agreed: 100000),
    ];
    expect(
      paymentTaskStatus(
        received: 50000,
        target: bookingPaymentTarget(
          acceptedPayments: payments,
          bookingId: 'b1',
          listedPrice: 200000,
        ),
        current: TaskStatus.todo,
      ),
      TaskStatus.inProgress,
    );
  });

  test('no agreed price falls back to the listed price', () {
    final payments = [_payment(bookingId: 'b1', amount: 100000)];
    expect(
      bookingPaymentTarget(
        acceptedPayments: payments,
        bookingId: 'b1',
        listedPrice: 200000,
      ),
      200000,
    );
    expect(
      paymentTaskStatus(
        received: 100000,
        target: bookingPaymentTarget(
          acceptedPayments: payments,
          bookingId: 'b1',
          listedPrice: 200000,
        ),
        current: TaskStatus.todo,
      ),
      TaskStatus.inProgress,
    );
  });
  test('half paid moves a to-do task to in progress', () {
    expect(
      paymentTaskStatus(
        received: 40000,
        target: 80000,
        current: TaskStatus.todo,
      ),
      TaskStatus.inProgress,
    );
  });

  test('fully paid moves a to-do or half task to done', () {
    expect(
      paymentTaskStatus(
        received: 80000,
        target: 80000,
        current: TaskStatus.todo,
      ),
      TaskStatus.done,
    );
    expect(
      paymentTaskStatus(
        received: 80000,
        target: 80000,
        current: TaskStatus.inProgress,
      ),
      TaskStatus.done,
    );
  });

  test('a done task never moves back, and no payment means no move', () {
    expect(
      paymentTaskStatus(
        received: 40000,
        target: 80000,
        current: TaskStatus.done,
      ),
      isNull,
    );
    expect(
      paymentTaskStatus(received: 0, target: 80000, current: TaskStatus.todo),
      isNull,
    );
    expect(
      paymentTaskStatus(
        received: 40000,
        target: 80000,
        current: TaskStatus.inProgress,
      ),
      isNull,
    );
  });

  test('new task categories map from their vendors', () {
    expect(
      taskCategoryForVendorCategory(VendorCategory.videography),
      TaskCategory.videography,
    );
    expect(
      taskCategoryForVendorCategory(VendorCategory.transportation),
      TaskCategory.transportation,
    );
    expect(
      taskCategoryForVendorCategory(VendorCategory.cake),
      TaskCategory.cake,
    );
    expect(
      taskCategoryForVendorCategory(VendorCategory.musicDj),
      TaskCategory.music,
    );
    expect(taskCategoryForVendorCategory(VendorCategory.other), isNull);
  });
}
