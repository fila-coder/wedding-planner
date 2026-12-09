import 'religion.dart';
import 'wedding_type.dart';

/// Central wedding profile object.
/// Connects budget, vendors, bookings, timeline, guests, invitations, payments.
class Wedding {
  const Wedding({
    required this.id,
    required this.ownerId,
    required this.brideName,
    required this.groomName,
    required this.weddingDate,
    required this.weddingType,
    required this.city,
    required this.expectedGuests,
    required this.totalBudgetEtb,
    this.religion,
    this.venueName,
    this.contactPhone,
    this.couplePhotoUrl,
    this.ceremonyTime,
    this.receptionTime,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String brideName;
  final String groomName;
  final DateTime weddingDate;
  final WeddingType weddingType;
  final Religion? religion;
  final String city;
  final String? venueName;
  final int expectedGuests;
  final double totalBudgetEtb;
  final String? contactPhone;
  final String? couplePhotoUrl;
  /// Human-readable time, e.g. "10:00 AM"
  final String? ceremonyTime;
  final String? receptionTime;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'brideName': brideName,
      'groomName': groomName,
      'weddingDate': weddingDate.toIso8601String(),
      'weddingType': weddingType.firestoreValue,
      'religion': religion?.firestoreValue,
      'city': city,
      'venueName': venueName,
      'expectedGuests': expectedGuests,
      'totalBudgetEtb': totalBudgetEtb,
      'contactPhone': contactPhone,
      'couplePhotoUrl': couplePhotoUrl,
      'ceremonyTime': ceremonyTime,
      'receptionTime': receptionTime,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Wedding.fromMap(String id, Map<String, dynamic> map) {
    return Wedding(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      brideName: map['brideName'] as String? ?? '',
      groomName: map['groomName'] as String? ?? '',
      weddingDate: map['weddingDate'] != null
          ? DateTime.tryParse(map['weddingDate'] as String) ?? DateTime.now()
          : DateTime.now(),
      weddingType: WeddingType.fromString(map['weddingType'] as String?),
      religion: Religion.fromString(map['religion'] as String?),
      city: map['city'] as String? ?? '',
      venueName: map['venueName'] as String?,
      expectedGuests: (map['expectedGuests'] as num?)?.toInt() ?? 0,
      totalBudgetEtb: (map['totalBudgetEtb'] as num?)?.toDouble() ?? 0,
      contactPhone: map['contactPhone'] as String?,
      couplePhotoUrl: map['couplePhotoUrl'] as String?,
      ceremonyTime: map['ceremonyTime'] as String?,
      receptionTime: map['receptionTime'] as String?,
      emergencyContactName: map['emergencyContactName'] as String?,
      emergencyContactPhone: map['emergencyContactPhone'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }

  Wedding copyWith({
    String? id,
    String? ownerId,
    String? brideName,
    String? groomName,
    DateTime? weddingDate,
    WeddingType? weddingType,
    Religion? religion,
    String? city,
    String? venueName,
    int? expectedGuests,
    double? totalBudgetEtb,
    String? contactPhone,
    String? couplePhotoUrl,
    String? ceremonyTime,
    String? receptionTime,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wedding(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      brideName: brideName ?? this.brideName,
      groomName: groomName ?? this.groomName,
      weddingDate: weddingDate ?? this.weddingDate,
      weddingType: weddingType ?? this.weddingType,
      religion: religion ?? this.religion,
      city: city ?? this.city,
      venueName: venueName ?? this.venueName,
      expectedGuests: expectedGuests ?? this.expectedGuests,
      totalBudgetEtb: totalBudgetEtb ?? this.totalBudgetEtb,
      contactPhone: contactPhone ?? this.contactPhone,
      couplePhotoUrl: couplePhotoUrl ?? this.couplePhotoUrl,
      ceremonyTime: ceremonyTime ?? this.ceremonyTime,
      receptionTime: receptionTime ?? this.receptionTime,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

