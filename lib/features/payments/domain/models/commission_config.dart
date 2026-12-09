/// Platform commission rates — configuration, not hard-coded in UI logic.
///
/// Commission is currently OFF (decided 2026-12-06): vendors pay Erkab
/// through the subscription only, so no commission is charged on
/// couple-to-vendor payments. The rates and [CommissionBreakdown.fromConfig]
/// are kept dormant for a future in-app payment flow; new payment records
/// use [CommissionBreakdown.zero] instead.
class CommissionConfig {
  const CommissionConfig({required this.coupleRate, required this.vendorRate});

  /// Share of base amount charged to the couple (e.g. 0.01 = 1%).
  final double coupleRate;

  /// Share of base amount deducted from the vendor (e.g. 0.02 = 2%).
  final double vendorRate;

  /// Default live rates (adjust via admin/config later).
  static const CommissionConfig standard = CommissionConfig(
    coupleRate: 0.01, // 1%
    vendorRate: 0.02, // 2%
  );

  double coupleCommission(double baseAmountEtb) =>
      _round(baseAmountEtb * coupleRate);

  double vendorCommission(double baseAmountEtb) =>
      _round(baseAmountEtb * vendorRate);

  double platformTotal(double baseAmountEtb) =>
      coupleCommission(baseAmountEtb) + vendorCommission(baseAmountEtb);

  /// Total the couple is charged (base + their commission).
  double couplePaysTotal(double baseAmountEtb) =>
      _round(baseAmountEtb + coupleCommission(baseAmountEtb));

  /// Net amount the vendor receives (base − their commission).
  double vendorReceives(double baseAmountEtb) =>
      _round(baseAmountEtb - vendorCommission(baseAmountEtb));

  static double _round(double v) => double.parse(v.toStringAsFixed(2));
}

/// Snapshot of commission applied to one payment (stored for history).
class CommissionBreakdown {
  const CommissionBreakdown({
    required this.baseAmountEtb,
    required this.coupleRate,
    required this.vendorRate,
    required this.coupleCommissionEtb,
    required this.vendorCommissionEtb,
    required this.couplePaysEtb,
    required this.vendorReceivesEtb,
    required this.platformEarningEtb,
  });

  final double baseAmountEtb;
  final double coupleRate;
  final double vendorRate;
  final double coupleCommissionEtb;
  final double vendorCommissionEtb;
  final double couplePaysEtb;
  final double vendorReceivesEtb;
  final double platformEarningEtb;

  factory CommissionBreakdown.fromConfig(
    double baseAmountEtb,
    CommissionConfig config,
  ) {
    final coupleC = config.coupleCommission(baseAmountEtb);
    final vendorC = config.vendorCommission(baseAmountEtb);
    return CommissionBreakdown(
      baseAmountEtb: baseAmountEtb,
      coupleRate: config.coupleRate,
      vendorRate: config.vendorRate,
      coupleCommissionEtb: coupleC,
      vendorCommissionEtb: vendorC,
      couplePaysEtb: config.couplePaysTotal(baseAmountEtb),
      vendorReceivesEtb: config.vendorReceives(baseAmountEtb),
      platformEarningEtb: coupleC + vendorC,
    );
  }

  /// No commission: the full amount is the amount. Rates are zero, the
  /// couple pays the base amount and the vendor receives it in full.
  factory CommissionBreakdown.zero(double baseAmountEtb) {
    return CommissionBreakdown(
      baseAmountEtb: baseAmountEtb,
      coupleRate: 0,
      vendorRate: 0,
      coupleCommissionEtb: 0,
      vendorCommissionEtb: 0,
      couplePaysEtb: baseAmountEtb,
      vendorReceivesEtb: baseAmountEtb,
      platformEarningEtb: 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'baseAmountEtb': baseAmountEtb,
    'coupleRate': coupleRate,
    'vendorRate': vendorRate,
    'coupleCommissionEtb': coupleCommissionEtb,
    'vendorCommissionEtb': vendorCommissionEtb,
    'couplePaysEtb': couplePaysEtb,
    'vendorReceivesEtb': vendorReceivesEtb,
    'platformEarningEtb': platformEarningEtb,
  };

  factory CommissionBreakdown.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return CommissionBreakdown.fromConfig(0, CommissionConfig.standard);
    }
    return CommissionBreakdown(
      baseAmountEtb: (map['baseAmountEtb'] as num?)?.toDouble() ?? 0,
      coupleRate: (map['coupleRate'] as num?)?.toDouble() ?? 0,
      vendorRate: (map['vendorRate'] as num?)?.toDouble() ?? 0,
      coupleCommissionEtb:
          (map['coupleCommissionEtb'] as num?)?.toDouble() ?? 0,
      vendorCommissionEtb:
          (map['vendorCommissionEtb'] as num?)?.toDouble() ?? 0,
      couplePaysEtb: (map['couplePaysEtb'] as num?)?.toDouble() ?? 0,
      vendorReceivesEtb: (map['vendorReceivesEtb'] as num?)?.toDouble() ?? 0,
      platformEarningEtb: (map['platformEarningEtb'] as num?)?.toDouble() ?? 0,
    );
  }
}
