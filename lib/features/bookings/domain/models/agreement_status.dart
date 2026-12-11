/// Whether the couple and the vendor agreed after the visit/talk
/// that follows an accepted booking. Decided by the couple only,
/// on the couple's booking card. Until the couple decides, a booking
/// is [undecided] and does not appear in the couple's payment
/// booking list. A booking marked [notAgreed] never appears there.
enum AgreementStatus {
  undecided,
  agreed,
  notAgreed;

  String get firestoreValue {
    switch (this) {
      case AgreementStatus.undecided:
        return 'undecided';
      case AgreementStatus.agreed:
        return 'agreed';
      case AgreementStatus.notAgreed:
        return 'notAgreed';
    }
  }

  static AgreementStatus fromString(String? value) {
    switch (value) {
      case 'agreed':
        return AgreementStatus.agreed;
      case 'notAgreed':
        return AgreementStatus.notAgreed;
      case 'undecided':
      default:
        return AgreementStatus.undecided;
    }
  }
}
