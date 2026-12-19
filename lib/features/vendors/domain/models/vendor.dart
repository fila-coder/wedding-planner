import '../../../wedding/domain/models/religion.dart';
import 'vendor_category.dart';

/// Vendor listing model for the marketplace (Module 6).
/// Full packages/services editing belongs to Module 7+.
class Vendor {
  const Vendor({
    required this.id,
    required this.businessName,
    required this.category,
    this.religion,
    required this.city,
    this.description,
    this.address,
    this.phone,
    this.email,
    this.tiktokUrl,
    this.instagramUrl,
    this.facebookUrl,
    this.photoUrls = const [],
    this.minPriceEtb,
    this.maxPriceEtb,
    this.rating,
    this.reviewCount = 0,
    this.isVerified = false,
    this.ownerId,
    this.createdAt,
    this.subscriptionValidUntil,
    this.isListed = true,
  });

  final String id;
  final String businessName;
  final VendorCategory category;

  /// For church/religious vendors: which religion they serve
  /// (Orthodox church, mosque, Protestant church...). Null for
  /// every other category. Couples with a religious wedding only
  /// see churches of their own religion in the marketplace.
  final Religion? religion;
  final String city;
  final String? description;
  final String? address;
  final String? phone;
  final String? email;

  /// Optional public social links, filled in by the vendor.
  /// Shown on the vendor details page for every couple.
  final String? tiktokUrl;
  final String? instagramUrl;
  final String? facebookUrl;
  final List<String> photoUrls;
  final double? minPriceEtb;
  final double? maxPriceEtb;
  final double? rating;
  final int reviewCount;
  final bool isVerified;
  final String? ownerId;
  final DateTime? createdAt;

  /// Latest approved paid-until date for this vendor, computed from
  /// approved subscription payments. Transient: never stored in the
  /// vendor document, so a vendor cannot extend it by editing
  /// their own profile.
  final DateTime? subscriptionValidUntil;

  /// Whether couples currently see this vendor in the marketplace,
  /// from the trial / paid period plus grace days. Transient: the
  /// repository computes it from [subscriptionValidUntil] and
  /// [createdAt]; it is never written by [toMap].
  final bool isListed;

  /// Maximum previous-work photos a vendor may show. Three is enough
  /// for a couple to judge the work and keeps the free image credits
  /// in check.
  static const int maxPhotos = 3;

  /// Returns [existing] plus [added], capped at [maxPhotos]. The
  /// first photos are never dropped for new ones: picking a fourth
  /// photo does not replace the three already there.
  static List<String> cappedPhotoUrls(
    List<String> existing,
    List<String> added,
  ) {
    final merged = [...existing, ...added];
    return merged.length <= maxPhotos ? merged : merged.sublist(0, maxPhotos);
  }

  Map<String, dynamic> toMap() => {
    'businessName': businessName,
    'category': category.firestoreValue,
    'religion': religion?.firestoreValue,
    'city': city,
    'description': description,
    'address': address,
    'phone': phone,
    'email': email,
    'tiktokUrl': tiktokUrl,
    'instagramUrl': instagramUrl,
    'facebookUrl': facebookUrl,
    'photoUrls': photoUrls,
    'minPriceEtb': minPriceEtb,
    'maxPriceEtb': maxPriceEtb,
    'rating': rating,
    'reviewCount': reviewCount,
    'isVerified': isVerified,
    'ownerId': ownerId,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory Vendor.fromMap(String id, Map<String, dynamic> map) {
    final photos = map['photoUrls'];
    return Vendor(
      id: id,
      businessName: map['businessName'] as String? ?? '',
      category: VendorCategory.fromString(map['category'] as String?),
      religion: Religion.fromString(map['religion'] as String?),
      city: map['city'] as String? ?? '',
      description: map['description'] as String?,
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      tiktokUrl: map['tiktokUrl'] as String?,
      instagramUrl: map['instagramUrl'] as String?,
      facebookUrl: map['facebookUrl'] as String?,
      photoUrls:
          photos is List ? photos.map((e) => e.toString()).toList() : const [],
      minPriceEtb: (map['minPriceEtb'] as num?)?.toDouble(),
      maxPriceEtb: (map['maxPriceEtb'] as num?)?.toDouble(),
      rating: (map['rating'] as num?)?.toDouble(),
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      isVerified: map['isVerified'] as bool? ?? false,
      ownerId: map['ownerId'] as String?,
      createdAt:
          map['createdAt'] != null
              ? DateTime.tryParse(map['createdAt'] as String)
              : null,
      subscriptionValidUntil:
          map['subscriptionValidUntil'] != null
              ? DateTime.tryParse(map['subscriptionValidUntil'] as String)
              : null,
    );
  }

  Vendor copyWith({
    String? id,
    String? businessName,
    VendorCategory? category,
    Religion? religion,
    String? city,
    String? description,
    String? address,
    String? phone,
    String? email,
    String? tiktokUrl,
    String? instagramUrl,
    String? facebookUrl,
    List<String>? photoUrls,
    double? minPriceEtb,
    double? maxPriceEtb,
    double? rating,
    int? reviewCount,
    bool? isVerified,
    String? ownerId,
    DateTime? createdAt,
    DateTime? subscriptionValidUntil,
    bool? isListed,
  }) {
    return Vendor(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      category: category ?? this.category,
      religion: religion ?? this.religion,
      city: city ?? this.city,
      description: description ?? this.description,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      tiktokUrl: tiktokUrl ?? this.tiktokUrl,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      photoUrls: photoUrls ?? this.photoUrls,
      minPriceEtb: minPriceEtb ?? this.minPriceEtb,
      maxPriceEtb: maxPriceEtb ?? this.maxPriceEtb,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isVerified: isVerified ?? this.isVerified,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      subscriptionValidUntil:
          subscriptionValidUntil ?? this.subscriptionValidUntil,
      isListed: isListed ?? this.isListed,
    );
  }
}
