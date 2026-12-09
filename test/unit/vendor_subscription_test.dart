import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_method.dart';
import 'package:wedding_planner_ethiopia/features/subscriptions/domain/models/subscription_plan.dart';
import 'package:wedding_planner_ethiopia/features/subscriptions/domain/models/subscription_status.dart';
import 'package:wedding_planner_ethiopia/features/subscriptions/domain/models/vendor_subscription.dart';

void main() {
  group('VendorSubscription', () {
    const sub = VendorSubscription(
      id: 'sub1',
      vendorId: 'v1',
      vendorName: 'Sewit Decore',
      ownerId: 'owner1',
      plan: SubscriptionPlan.annual,
      amountEtb: 3000,
      method: PaymentMethod.telebirr,
      status: SubscriptionStatus.pending,
      transactionId: 'TX123',
      receiptUrl: 'https://example.com/receipt.jpg',
      submittedAt: null,
    );

    test('toMap/fromMap round-trip keeps plan, method and status', () {
      final restored = VendorSubscription.fromMap('sub1', sub.toMap());
      expect(restored.vendorId, 'v1');
      expect(restored.plan, SubscriptionPlan.annual);
      expect(restored.amountEtb, 3000);
      expect(restored.method, PaymentMethod.telebirr);
      expect(restored.status, SubscriptionStatus.pending);
      expect(restored.transactionId, 'TX123');
      expect(restored.paidUntil, isNull);
    });

    test('copyWith can mark a payment approved with a paid period', () {
      final approved = sub.copyWith(
        status: SubscriptionStatus.approved,
        decidedBy: 'admin1',
        paidFrom: DateTime.utc(2026, 12, 6),
        paidUntil: DateTime.utc(2027, 12, 6),
      );
      expect(approved.status, SubscriptionStatus.approved);
      expect(approved.paidUntil, DateTime.utc(2027, 12, 6));
      expect(approved.transactionId, 'TX123');
      expect(sub.status, SubscriptionStatus.pending);
    });

    test('unknown plan/method/status fall back safely', () {
      final restored = VendorSubscription.fromMap('x', {
        'vendorId': 'v1',
        'plan': 'weekly',
        'method': 'crypto',
        'status': 'done',
      });
      expect(restored.plan, SubscriptionPlan.monthly);
      expect(restored.method, PaymentMethod.other);
      expect(restored.status, SubscriptionStatus.pending);
    });
  });
}
