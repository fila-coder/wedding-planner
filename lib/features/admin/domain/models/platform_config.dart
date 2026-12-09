import '../../../payments/domain/models/commission_config.dart';

/// Live platform settings stored in Firestore `platform_config/main`.
class PlatformConfig {
  const PlatformConfig({
    required this.coupleCommissionRate,
    required this.vendorCommissionRate,
  });

  final double coupleCommissionRate;
  final double vendorCommissionRate;

  CommissionConfig get commissionConfig => CommissionConfig(
        coupleRate: coupleCommissionRate,
        vendorRate: vendorCommissionRate,
      );

  static PlatformConfig fromCommission(CommissionConfig c) => PlatformConfig(
        coupleCommissionRate: c.coupleRate,
        vendorCommissionRate: c.vendorRate,
      );

  static const PlatformConfig defaults = PlatformConfig(
    coupleCommissionRate: 0.01,
    vendorCommissionRate: 0.02,
  );

  Map<String, dynamic> toMap() => {
        'coupleCommissionRate': coupleCommissionRate,
        'vendorCommissionRate': vendorCommissionRate,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };

  factory PlatformConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return defaults;
    return PlatformConfig(
      coupleCommissionRate:
          (map['coupleCommissionRate'] as num?)?.toDouble() ?? 0.01,
      vendorCommissionRate:
          (map['vendorCommissionRate'] as num?)?.toDouble() ?? 0.02,
    );
  }
}
