import 'agreement_status.dart';
import 'booking_status.dart';

/// A booking request from a couple to a vendor.
class Booking {
  const Booking({
    required this.id,
    required this.weddingId,
    required this.coupleId,
    required this.vendorId,
    required this.vendorName,
    this.coupleName,
    required this.status,
    this.agreementStatus = AgreementStatus.undecided,
    required this.requestedDate,
    this.requestedTime,
    this.serviceId,
    this.serviceName,
    this.packageId,
    this.packageName,
    this.priceEtb,
    this.isFree = false,
    this.agreedPriceEtb,
    this.notes,
    this.vendorMessage,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String weddingId;
  final String coupleId;
  final String vendorId;
  final String vendorName;

  /// Couple names at booking time, so the vendor can tell bookings
  /// (and payment records) apart. Null on bookings made before this.
  final String? coupleName;
  final BookingStatus status;

  /// Whether the couple agreed with the vendor after the visit/talk.
  /// Undecided on bookings made before this choice existed.
  final AgreementStatus agreementStatus;
  final DateTime requestedDate;
  final String? requestedTime;
  final String? serviceId;
  final String? serviceName;
  final String? packageId;
  final String? packageName;
  final double? priceEtb;

  /// Booked from a free service (for example a church ceremony
  /// offered free). No payment is ever recorded for this booking:
  /// no Pay now popup, no payment dropdown entry, no summary.
  final bool isFree;

  /// Price the couple and vendor agreed after talking (call, workshop
  /// visit), which may be lower or higher than the listed [priceEtb].
  /// Kept on the booking document for history only: it never changes
  /// the booking's price. The booking always shows the listed fee,
  /// and the agreed price is saved on the payment record instead.
  final double? agreedPriceEtb;

  /// The amount payments count against: always the listed fee. The
  /// listed fee stays on the vendor's page for other couples, and a
  /// payment's agreed price never rewrites the booking.
  double? get targetPriceEtb => priceEtb;

  final String? notes;
  final String? vendorMessage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
    'weddingId': weddingId,
    'coupleId': coupleId,
    'vendorId': vendorId,
    'vendorName': vendorName,
    'coupleName': coupleName,
    'status': status.firestoreValue,
    'agreementStatus': agreementStatus.firestoreValue,
    'requestedDate': requestedDate.toIso8601String(),
    'requestedTime': requestedTime,
    'serviceId': serviceId,
    'serviceName': serviceName,
    'packageId': packageId,
    'packageName': packageName,
    'priceEtb': priceEtb,
    'isFree': isFree,
    'agreedPriceEtb': agreedPriceEtb,
    'notes': notes,
    'vendorMessage': vendorMessage,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      coupleId: map['coupleId'] as String? ?? '',
      vendorId: map['vendorId'] as String? ?? '',
      vendorName: map['vendorName'] as String? ?? '',
      coupleName: map['coupleName'] as String?,
      status: BookingStatus.fromString(map['status'] as String?),
      agreementStatus: AgreementStatus.fromString(
        map['agreementStatus'] as String?,
      ),
      requestedDate:
          map['requestedDate'] != null
              ? DateTime.tryParse(map['requestedDate'] as String) ??
                  DateTime.now()
              : DateTime.now(),
      requestedTime: map['requestedTime'] as String?,
      serviceId: map['serviceId'] as String?,
      serviceName: map['serviceName'] as String?,
      packageId: map['packageId'] as String?,
      packageName: map['packageName'] as String?,
      priceEtb: (map['priceEtb'] as num?)?.toDouble(),
      isFree: map['isFree'] as bool? ?? false,
      agreedPriceEtb: (map['agreedPriceEtb'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      vendorMessage: map['vendorMessage'] as String?,
      createdAt:
          map['createdAt'] != null
              ? DateTime.tryParse(map['createdAt'] as String)
              : null,
      updatedAt:
          map['updatedAt'] != null
              ? DateTime.tryParse(map['updatedAt'] as String)
              : null,
    );
  }

  Booking copyWith({
    BookingStatus? status,
    AgreementStatus? agreementStatus,
    String? vendorMessage,
    double? agreedPriceEtb,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id,
      weddingId: weddingId,
      coupleId: coupleId,
      vendorId: vendorId,
      vendorName: vendorName,
      coupleName: coupleName ?? this.coupleName,
      status: status ?? this.status,
      agreementStatus: agreementStatus ?? this.agreementStatus,
      requestedDate: requestedDate,
      requestedTime: requestedTime,
      serviceId: serviceId,
      serviceName: serviceName,
      packageId: packageId,
      packageName: packageName,
      priceEtb: priceEtb,
      isFree: isFree,
      agreedPriceEtb: agreedPriceEtb ?? this.agreedPriceEtb,
      notes: notes,
      vendorMessage: vendorMessage ?? this.vendorMessage,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
