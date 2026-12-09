import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/commission_config.dart';

void main() {
  group('CommissionConfig', () {
    const config = CommissionConfig(coupleRate: 0.01, vendorRate: 0.02);

    test('calculates couple commission at 1%', () {
      expect(config.coupleCommission(10000), 100);
    });

    test('calculates vendor commission at 2%', () {
      expect(config.vendorCommission(10000), 200);
    });

    test('couple pays base + couple commission', () {
      expect(config.couplePaysTotal(10000), 10100);
    });

    test('vendor receives base - vendor commission', () {
      expect(config.vendorReceives(10000), 9800);
    });

    test('platform total is sum of both commissions', () {
      expect(config.platformTotal(10000), 300);
    });

    test('CommissionBreakdown.fromConfig matches config math', () {
      final b = CommissionBreakdown.fromConfig(10000, config);
      expect(b.couplePaysEtb, 10100);
      expect(b.vendorReceivesEtb, 9800);
      expect(b.platformEarningEtb, 300);
    });

    test('CommissionBreakdown.zero charges no commission', () {
      final b = CommissionBreakdown.zero(10000);
      expect(b.coupleRate, 0);
      expect(b.vendorRate, 0);
      expect(b.coupleCommissionEtb, 0);
      expect(b.vendorCommissionEtb, 0);
      expect(b.couplePaysEtb, 10000);
      expect(b.vendorReceivesEtb, 10000);
      expect(b.platformEarningEtb, 0);
    });
  });
}
