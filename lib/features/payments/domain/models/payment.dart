import 'commission_config.dart';
import 'payment_method.dart';
import 'payment_status.dart';

class Payment {
  const Payment({
    required this.id,
    required this.weddingId,
    required this.coupleId,
    required this.vendorId,
    required this.vendorName,
    required this.status,
    required this.method,
    required this.commission,
    this.bookingId,
    this.agreedPriceEtb,
    this.servicePriceEtb,
    this.note,
    this.receiptImageUrl,
    this.createdByRole = 'couple',
    this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  final String id;
  final String weddingId;
  final String coupleId;
  final String vendorId;
  final String vendorName;
  final PaymentStatus status;
  final PaymentMethod method;
  final CommissionBreakdown commission;
  final String? bookingId;
  final String? note;
  final String? receiptImageUrl;

  /// The total the couple and vendor agreed for this booking, as
  /// entered when this record was added. Shown on the record next
  /// to the amount paid, so both sides see the agreed price even
  /// when it differs from the amount of this one payment. Null for
  /// records saved without an agreed price, including older ones.
  final double? agreedPriceEtb;

  /// The vendor's listed service price for the booking at the time
  /// this record was added. Shown on the record next to the agreed
  /// price, so the couple sees both numbers. Null for records with
  /// no booking, including older ones.
  final double? servicePriceEtb;

  /// Who recorded this payment: 'couple' or 'vendor'. The other side
  /// accepts or rejects it; the creator cannot accept their own record.
  final String createdByRole;

  bool get isCreatedByVendor => createdByRole == 'vendor';

  /// Short reference both sides can quote for the same record.
  String get shortId =>
      id.length >= 6 ? id.substring(0, 6).toUpperCase() : id.toUpperCase();
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  double get baseAmountEtb => commission.baseAmountEtb;

  Payment copyWith({
    PaymentStatus? status,
    PaymentMethod? method,
    CommissionBreakdown? commission,
    String? note,
    String? receiptImageUrl,
    double? agreedPriceEtb,
    double? servicePriceEtb,
    DateTime? completedAt,
  }) {
    return Payment(
      id: id,
      weddingId: weddingId,
      coupleId: coupleId,
      vendorId: vendorId,
      vendorName: vendorName,
      status: status ?? this.status,
      method: method ?? this.method,
      commission: commission ?? this.commission,
      bookingId: bookingId,
      agreedPriceEtb: agreedPriceEtb ?? this.agreedPriceEtb,
      servicePriceEtb: servicePriceEtb ?? this.servicePriceEtb,
      note: note ?? this.note,
      receiptImageUrl: receiptImageUrl ?? this.receiptImageUrl,
      createdByRole: createdByRole,
      createdAt: createdAt,
      updatedAt: updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  /// Total base amount received for one booking, counting only
  /// completed payments: the vendor's ledger for partial payments.
  static double receivedTotalForBooking(
    List<Payment> payments,
    String bookingId,
  ) {
    return payments
        .where(
          (p) =>
              p.bookingId == bookingId && p.status == PaymentStatus.completed,
        )
        .fold(0.0, (sum, p) => sum + p.baseAmountEtb);
  }
  double get couplePaysEtb => commission.couplePaysEtb;
  double get vendorReceivesEtb => commission.vendorReceivesEtb;
  double get platformEarningEtb => commission.platformEarningEtb;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'coupleId': coupleId,
        'vendorId': vendorId,
        'vendorName': vendorName,
        'status': status.firestoreValue,
        'method': method.firestoreValue,
        'commission': commission.toMap(),
        'bookingId': bookingId,
        'agreedPriceEtb': agreedPriceEtb,
        'servicePriceEtb': servicePriceEtb,
        'note': note,
        'receiptImageUrl': receiptImageUrl,
        'createdByRole': createdByRole,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Payment.fromMap(String id, Map<String, dynamic> map) {
    return Payment(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      coupleId: map['coupleId'] as String? ?? '',
      vendorId: map['vendorId'] as String? ?? '',
      vendorName: map['vendorName'] as String? ?? '',
      status: PaymentStatus.fromString(map['status'] as String?),
      method: PaymentMethod.fromString(map['method'] as String?),
      commission: CommissionBreakdown.fromMap(
        map['commission'] as Map<String, dynamic>?,
      ),
      bookingId: map['bookingId'] as String?,
      agreedPriceEtb: (map['agreedPriceEtb'] as num?)?.toDouble(),
      servicePriceEtb: (map['servicePriceEtb'] as num?)?.toDouble(),
      note: map['note'] as String?,
      receiptImageUrl: map['receiptImageUrl'] as String?,
      createdByRole: map['createdByRole'] as String? ?? 'couple',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.tryParse(map['completedAt'] as String)
          : null,
    );
  }
}
