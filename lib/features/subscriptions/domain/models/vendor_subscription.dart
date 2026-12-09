import '../../../payments/domain/models/payment_method.dart';
import 'subscription_plan.dart';
import 'subscription_status.dart';

/// One vendor subscription payment, stored in Firestore
/// `vendor_subscriptions`.
///
/// The vendor pays Erkab outside the app (Telebirr / bank transfer),
/// then submits the transaction ID and an optional receipt screenshot.
/// The record stays `pending` until an admin approves it; only then
/// are [paidFrom]/[paidUntil] set and the listing extended. The
/// vendor can never approve their own payment — Firestore rules
/// allow only admins to change the status.
class VendorSubscription {
  const VendorSubscription({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.ownerId,
    required this.plan,
    required this.amountEtb,
    required this.method,
    required this.status,
    required this.transactionId,
    this.receiptUrl,
    this.submittedAt,
    this.decidedBy,
    this.decidedAt,
    this.paidFrom,
    this.paidUntil,
    this.rejectionReason,
  });

  final String id;
  final String vendorId;
  final String vendorName;
  final String ownerId;
  final SubscriptionPlan plan;
  final double amountEtb;
  final PaymentMethod method;
  final SubscriptionStatus status;
  final String transactionId;
  final String? receiptUrl;
  final DateTime? submittedAt;
  final String? decidedBy;
  final DateTime? decidedAt;
  final DateTime? paidFrom;
  final DateTime? paidUntil;
  final String? rejectionReason;

  VendorSubscription copyWith({
    String? id,
    String? vendorId,
    String? vendorName,
    String? ownerId,
    SubscriptionPlan? plan,
    double? amountEtb,
    PaymentMethod? method,
    SubscriptionStatus? status,
    String? transactionId,
    String? receiptUrl,
    DateTime? submittedAt,
    String? decidedBy,
    DateTime? decidedAt,
    DateTime? paidFrom,
    DateTime? paidUntil,
    String? rejectionReason,
  }) {
    return VendorSubscription(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      ownerId: ownerId ?? this.ownerId,
      plan: plan ?? this.plan,
      amountEtb: amountEtb ?? this.amountEtb,
      method: method ?? this.method,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      submittedAt: submittedAt ?? this.submittedAt,
      decidedBy: decidedBy ?? this.decidedBy,
      decidedAt: decidedAt ?? this.decidedAt,
      paidFrom: paidFrom ?? this.paidFrom,
      paidUntil: paidUntil ?? this.paidUntil,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  Map<String, dynamic> toMap() => {
        'vendorId': vendorId,
        'vendorName': vendorName,
        'ownerId': ownerId,
        'plan': plan.firestoreValue,
        'amountEtb': amountEtb,
        'method': method.firestoreValue,
        'status': status.firestoreValue,
        'transactionId': transactionId,
        'receiptUrl': receiptUrl,
        'submittedAt': submittedAt?.toIso8601String(),
        'decidedBy': decidedBy,
        'decidedAt': decidedAt?.toIso8601String(),
        'paidFrom': paidFrom?.toIso8601String(),
        'paidUntil': paidUntil?.toIso8601String(),
        'rejectionReason': rejectionReason,
      };

  factory VendorSubscription.fromMap(String id, Map<String, dynamic> map) {
    DateTime? parseDate(Object? value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return VendorSubscription(
      id: id,
      vendorId: map['vendorId'] as String? ?? '',
      vendorName: map['vendorName'] as String? ?? '',
      ownerId: map['ownerId'] as String? ?? '',
      plan: SubscriptionPlan.fromString(map['plan'] as String?),
      amountEtb: (map['amountEtb'] as num?)?.toDouble() ?? 0,
      method: PaymentMethod.fromString(map['method'] as String?),
      status: SubscriptionStatus.fromString(map['status'] as String?),
      transactionId: map['transactionId'] as String? ?? '',
      receiptUrl: map['receiptUrl'] as String?,
      submittedAt: parseDate(map['submittedAt']),
      decidedBy: map['decidedBy'] as String?,
      decidedAt: parseDate(map['decidedAt']),
      paidFrom: parseDate(map['paidFrom']),
      paidUntil: parseDate(map['paidUntil']),
      rejectionReason: map['rejectionReason'] as String?,
    );
  }
}
