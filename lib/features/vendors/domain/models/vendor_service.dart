/// A single service offered by a vendor.
class VendorService {
  const VendorService({
    required this.id,
    required this.vendorId,
    required this.name,
    this.description,
    this.priceEtb,
    this.isFree = false,
    this.durationMinutes,
    this.imageUrl,
    this.imageUrls = const [],
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String vendorId;
  final String name;
  final String? description;
  final double? priceEtb;

  /// The vendor offers this service free of charge (common for
  /// church ceremony services). Shown as "Free", never a price.
  final bool isFree;
  final int? durationMinutes;

  /// Primary / first portfolio image.
  final String? imageUrl;

  /// Previous work photos for couples to review quality.
  final List<String> imageUrls;
  final bool isActive;
  final DateTime? createdAt;

  List<String> get allImages {
    final list = <String>[...imageUrls];
    if (imageUrl != null && imageUrl!.isNotEmpty && !list.contains(imageUrl)) {
      list.insert(0, imageUrl!);
    }
    return list;
  }

  Map<String, dynamic> toMap() => {
    'vendorId': vendorId,
    'name': name,
    'description': description,
    'priceEtb': priceEtb,
    'isFree': isFree,
    'durationMinutes': durationMinutes,
    'imageUrl': imageUrl,
    'imageUrls': imageUrls,
    'isActive': isActive,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory VendorService.fromMap(String id, Map<String, dynamic> map) {
    final raw = map['imageUrls'];
    final urls =
        raw is List
            ? raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
            : <String>[];
    return VendorService(
      id: id,
      vendorId: map['vendorId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String?,
      priceEtb: (map['priceEtb'] as num?)?.toDouble(),
      isFree: map['isFree'] as bool? ?? false,
      durationMinutes: (map['durationMinutes'] as num?)?.toInt(),
      imageUrl: map['imageUrl'] as String?,
      imageUrls: urls,
      isActive: map['isActive'] as bool? ?? true,
      createdAt:
          map['createdAt'] != null
              ? DateTime.tryParse(map['createdAt'] as String)
              : null,
    );
  }
}
