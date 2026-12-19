/// Marketplace vendor categories.
/// Extensible — add categories without rewriting marketplace architecture.
enum VendorCategory {
  hotels,
  weddingHalls,
  churchReligious,
  decorations,
  photography,
  videography,
  makeup,
  clothing,
  transportation,
  flowers,
  cake,
  musicDj,
  catering,
  invitationPrinting,
  other;

  String get firestoreValue {
    switch (this) {
      case VendorCategory.hotels:
        return 'hotels';
      case VendorCategory.weddingHalls:
        return 'wedding_halls';
      case VendorCategory.churchReligious:
        return 'church_religious';
      case VendorCategory.decorations:
        return 'decorations';
      case VendorCategory.photography:
        return 'photography';
      case VendorCategory.videography:
        return 'videography';
      case VendorCategory.makeup:
        return 'makeup';
      case VendorCategory.clothing:
        return 'clothing';
      case VendorCategory.transportation:
        return 'transportation';
      case VendorCategory.flowers:
        return 'flowers';
      case VendorCategory.cake:
        return 'cake';
      case VendorCategory.musicDj:
        return 'music_dj';
      case VendorCategory.catering:
        return 'catering';
      case VendorCategory.invitationPrinting:
        return 'invitation_printing';
      case VendorCategory.other:
        return 'other';
    }
  }

  static VendorCategory fromString(String? value) {
    switch (value) {
      case 'hotels':
        return VendorCategory.hotels;
      case 'wedding_halls':
        return VendorCategory.weddingHalls;
      case 'church_religious':
        return VendorCategory.churchReligious;
      case 'decorations':
        return VendorCategory.decorations;
      case 'photography':
        return VendorCategory.photography;
      case 'videography':
        return VendorCategory.videography;
      case 'makeup':
        return VendorCategory.makeup;
      case 'clothing':
        return VendorCategory.clothing;
      case 'transportation':
        return VendorCategory.transportation;
      case 'flowers':
        return VendorCategory.flowers;
      case 'cake':
        return VendorCategory.cake;
      case 'music_dj':
        return VendorCategory.musicDj;
      case 'catering':
        return VendorCategory.catering;
      case 'invitation_printing':
        return VendorCategory.invitationPrinting;
      case 'other':
      default:
        return VendorCategory.other;
    }
  }

  static const List<VendorCategory> all = VendorCategory.values;
}
