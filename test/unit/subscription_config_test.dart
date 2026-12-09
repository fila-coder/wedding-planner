import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/subscriptions/domain/models/subscription_config.dart';
import 'package:wedding_planner_ethiopia/features/subscriptions/domain/models/subscription_plan.dart';

void main() {
  group('SubscriptionConfig defaults (approved amounts)', () {
    test('monthly is 300 ETB, annual is 3000 ETB', () {
      expect(SubscriptionConfig.defaults.monthlyFeeEtb, 300);
      expect(SubscriptionConfig.defaults.annualFeeEtb, 3000);
      expect(
        SubscriptionConfig.defaults.feeFor(SubscriptionPlan.monthly),
        300,
      );
      expect(
        SubscriptionConfig.defaults.feeFor(SubscriptionPlan.annual),
        3000,
      );
    });

    test('trial is 14 days, grace is 3 days', () {
      expect(SubscriptionConfig.defaults.trialDays, 14);
      expect(SubscriptionConfig.defaults.graceDays, 3);
    });

    test('payment details are empty until set in Firestore', () {
      expect(SubscriptionConfig.defaults.hasPaymentDetails, isFalse);
      expect(SubscriptionConfig.defaults.telebirrNumber, '');
      expect(SubscriptionConfig.defaults.cbeAccountNumber, '');
      expect(SubscriptionConfig.defaults.boaAccountNumber, '');
    });

    test('fromMap falls back to defaults for missing fields', () {
      final config = SubscriptionConfig.fromMap(null);
      expect(config.monthlyFeeEtb, 300);
      expect(config, isNotNull);
      final partial = SubscriptionConfig.fromMap({'monthlyFeeEtb': 500});
      expect(partial.monthlyFeeEtb, 500);
      expect(partial.annualFeeEtb, 3000);
      expect(partial.trialDays, 14);
    });
  });

  group('Listing visibility', () {
    const config = SubscriptionConfig.defaults;
    final created = DateTime.utc(2026, 12, 1);

    bool listed({DateTime? validUntil, required DateTime now}) =>
        config.isListed(createdAt: created, validUntil: validUntil, now: now);

    test('listed during the 14-day trial', () {
      expect(listed(now: DateTime.utc(2026, 12, 10)), isTrue);
      expect(listed(now: DateTime.utc(2026, 12, 15)), isTrue);
    });

    test('listed during the 3 grace days after the trial', () {
      // Trial ends 15 Dec, grace ends 18 Dec.
      expect(listed(now: DateTime.utc(2026, 12, 18)), isTrue);
    });

    test('hidden after trial + grace with no payment', () {
      expect(listed(now: DateTime.utc(2026, 12, 19)), isFalse);
    });

    test('approved payment extends listing past the trial', () {
      expect(
        listed(
          validUntil: DateTime.utc(2027, 1, 15),
          now: DateTime.utc(2026, 12, 25),
        ),
        isTrue,
      );
    });

    test('no dates at all stays listed (legacy vendor)', () {
      expect(
        config.isListed(createdAt: null, validUntil: null, now: DateTime.utc(2026, 12, 25)),
        isTrue,
      );
    });
  });

  group('Paid periods', () {
    const config = SubscriptionConfig.defaults;

    test('monthly adds one calendar month', () {
      expect(
        config.paidUntilFor(
          paidFrom: DateTime.utc(2026, 12, 6),
          plan: SubscriptionPlan.monthly,
        ),
        DateTime.utc(2027, 1, 6),
      );
    });

    test('annual adds twelve calendar months', () {
      expect(
        config.paidUntilFor(
          paidFrom: DateTime.utc(2026, 12, 6),
          plan: SubscriptionPlan.annual,
        ),
        DateTime.utc(2027, 12, 6),
      );
    });

    test('addMonths clamps 31 Jan to 28 Feb', () {
      expect(
        SubscriptionConfig.addMonths(DateTime.utc(2026, 1, 31), 1),
        DateTime.utc(2026, 2, 28),
      );
    });
  });
}
