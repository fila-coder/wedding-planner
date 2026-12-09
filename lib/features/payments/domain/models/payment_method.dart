/// Local payment methods — gateway integration can map onto these later.
enum PaymentMethod {
  cash,
  bankTransfer,
  telebirr,
  other;

  String get firestoreValue {
    switch (this) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.bankTransfer:
        return 'bank_transfer';
      case PaymentMethod.telebirr:
        return 'telebirr';
      case PaymentMethod.other:
        return 'other';
    }
  }

  static PaymentMethod fromString(String? value) {
    switch (value) {
      case 'cash':
        return PaymentMethod.cash;
      case 'bank_transfer':
        return PaymentMethod.bankTransfer;
      case 'telebirr':
        return PaymentMethod.telebirr;
      case 'other':
      default:
        return PaymentMethod.other;
    }
  }
}
