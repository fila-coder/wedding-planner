/// Which side of the family the guest belongs to.
enum GuestSide {
  bride,
  groom,
  both;

  String get firestoreValue {
    switch (this) {
      case GuestSide.bride:
        return 'bride';
      case GuestSide.groom:
        return 'groom';
      case GuestSide.both:
        return 'both';
    }
  }

  static GuestSide fromString(String? value) {
    switch (value) {
      case 'bride':
        return GuestSide.bride;
      case 'groom':
        return GuestSide.groom;
      case 'both':
      default:
        return GuestSide.both;
    }
  }
}
