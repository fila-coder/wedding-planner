/// A priced package bundling services or offerings from a vendor.
class VendorPackage {
  const VendorPackage({
    required this.id,
    required this.vendorId,
    required this.name,
    this.description,
    required this.priceEtb,
    this.includedItems = const [],
    this.imageUrl,
    this.imageUrls = const [],
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String vendorId;
  final String name;
  final String? description;
  final double priceEtb;
  final List<String> includedItems;
  final String? imageUrl;
  final List<String> imageUrls;
  final bool isActive;
  final DateTime? createdAt;

  List<String> get allImages {
    final list = <String>[...imageUrls];
    if (imageUrl != null &&
        imageUrl!.isNotEmpty &&
        !list.contains(imageUrl)) {
      list.insert(0, imageUrl!);
    }
    return list;
  }

  Map<String, dynamic> toMap() => {
        'vendorId': vendorId,
        'name': name,
        'description': description,
        'priceEtb': priceEtb,
        'includedItems': includedItems,
        'imageUrl': imageUrl,
        'imageUrls': imageUrls,
        'isActive': isActive,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory VendorPackage.fromMap(String id, Map<String, dynamic> map) {
    final items = map['includedItems'];
    final raw = map['imageUrls'];
    final urls = raw is List
        ? raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    return VendorPackage(
      id: id,
      vendorId: map['vendorId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String?,
      priceEtb: (map['priceEtb'] as num?)?.toDouble() ?? 0,
      includedItems: items is List
          ? items.map((e) => e.toString()).toList()
          : const [],
      imageUrl: map['imageUrl'] as String?,
      imageUrls: urls,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
