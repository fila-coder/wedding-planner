import 'subscription_plan.dart';

/// Live subscription settings, stored in Firestore
/// `platform_config/subscription`.
///
/// Prices and trial/grace lengths have code defaults (the amounts
/// Fili approved: 300 ETB monthly, 3,000 ETB annual, 14-day trial,
/// 3 days grace). Erkab's payment details have NO code defaults:
/// they are empty until Fili sets them in the Firestore Console, so
/// no account number is ever hard-coded in the app. The pay screen
/// shows "details not set yet" while any shown detail is empty.
class SubscriptionConfig {
  const SubscriptionConfig({
    required this.monthlyFeeEtb,
    required this.annualFeeEtb,
    required this.trialDays,
    required this.graceDays,
    this.telebirrNumber = '',
    this.telebirrName = '',
    this.cbeAccountNumber = '',
    this.cbeAccountName = '',
    this.boaAccountNumber = '',
    this.boaAccountName = '',
  });

  final double monthlyFeeEtb;
  final double annualFeeEtb;
  final int trialDays;
  final int graceDays;

  /// Erkab's receiving details, shown to vendors on the pay screen.
  /// Empty until set in `platform_config/subscription`.
  final String telebirrNumber;
  final String telebirrName;
  final String cbeAccountNumber;
  final String cbeAccountName;
  final String boaAccountNumber;
  final String boaAccountName;

  static const SubscriptionConfig defaults = SubscriptionConfig(
    monthlyFeeEtb: 300,
    annualFeeEtb: 3000,
    trialDays: 14,
    graceDays: 3,
  );

  double feeFor(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.monthly:
        return monthlyFeeEtb;
      case SubscriptionPlan.annual:
        return annualFeeEtb;
    }
  }

  /// True when at least one payment method has both a number and a
  /// name for vendors to pay to.
  bool get hasPaymentDetails {
    return (telebirrNumber.isNotEmpty && telebirrName.isNotEmpty) ||
        (cbeAccountNumber.isNotEmpty && cbeAccountName.isNotEmpty) ||
        (boaAccountNumber.isNotEmpty && boaAccountName.isNotEmpty);
  }

  /// Last day of the free trial for a vendor created at [createdAt].
  DateTime trialEnd(DateTime createdAt) =>
      createdAt.add(Duration(days: trialDays));

  /// Last day a vendor stays listed, given the latest approved
  /// paid-until date ([validUntil], null when never paid). The trial
  /// always applies, so a paid period ending before the trial ends
  /// does not cut the trial short. Grace days extend both.
  DateTime? listedUntil({
    required DateTime? createdAt,
    required DateTime? validUntil,
  }) {
    final trial = createdAt == null ? null : trialEnd(createdAt);
    DateTime? end = trial;
    if (validUntil != null && (end == null || validUntil.isAfter(end))) {
      end = validUntil;
    }
    if (end == null) return null;
    return end.add(Duration(days: graceDays));
  }

  /// Whether a vendor is listed for couples at [now].
  ///
  /// No dates at all (legacy vendor) stays listed; otherwise the
  /// vendor is listed through the end of trial/grace, inclusive.
  bool isListed({
    required DateTime? createdAt,
    required DateTime? validUntil,
    required DateTime now,
  }) {
    final until = listedUntil(createdAt: createdAt, validUntil: validUntil);
    if (until == null) return true;
    return !now.isAfter(until);
  }

  /// Paid-until date for a payment starting at [paidFrom].
  DateTime paidUntilFor({
    required DateTime paidFrom,
    required SubscriptionPlan plan,
  }) =>
      addMonths(paidFrom, plan.durationMonths);

  /// Add calendar months, clamping the day (31 Jan + 1 month = 28 Feb).
  static DateTime addMonths(DateTime date, int months) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final year = totalMonths ~/ 12;
    final month = (totalMonths % 12) + 1;
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime.utc(
      year,
      month,
      day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  Map<String, dynamic> toMap() => {
        'monthlyFeeEtb': monthlyFeeEtb,
        'annualFeeEtb': annualFeeEtb,
        'trialDays': trialDays,
        'graceDays': graceDays,
        'telebirrNumber': telebirrNumber,
        'telebirrName': telebirrName,
        'cbeAccountNumber': cbeAccountNumber,
        'cbeAccountName': cbeAccountName,
        'boaAccountNumber': boaAccountNumber,
        'boaAccountName': boaAccountName,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      };

  factory SubscriptionConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return defaults;
    double numOr(double? value, double fallback) =>
        value ?? fallback;
    return SubscriptionConfig(
      monthlyFeeEtb: numOr(
        (map['monthlyFeeEtb'] as num?)?.toDouble(),
        defaults.monthlyFeeEtb,
      ),
      annualFeeEtb: numOr(
        (map['annualFeeEtb'] as num?)?.toDouble(),
        defaults.annualFeeEtb,
      ),
      trialDays:
          (map['trialDays'] as num?)?.toInt() ?? defaults.trialDays,
      graceDays:
          (map['graceDays'] as num?)?.toInt() ?? defaults.graceDays,
      telebirrNumber: map['telebirrNumber'] as String? ?? '',
      telebirrName: map['telebirrName'] as String? ?? '',
      cbeAccountNumber: map['cbeAccountNumber'] as String? ?? '',
      cbeAccountName: map['cbeAccountName'] as String? ?? '',
      boaAccountNumber: map['boaAccountNumber'] as String? ?? '',
      boaAccountName: map['boaAccountName'] as String? ?? '',
    );
  }
}
