/// Where the wedding is primarily celebrated.
/// Extensible — add types without rewriting architecture.
enum WeddingType {
  hotelVenue,
  churchReligious;

  String get firestoreValue {
    switch (this) {
      case WeddingType.hotelVenue:
        return 'hotel_venue';
      case WeddingType.churchReligious:
        return 'church_religious';
    }
  }

  static WeddingType fromString(String? value) {
    switch (value) {
      case 'church_religious':
        return WeddingType.churchReligious;
      case 'hotel_venue':
      default:
        return WeddingType.hotelVenue;
    }
  }
}
