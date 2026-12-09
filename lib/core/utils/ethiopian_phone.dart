/// Normalizes an Ethiopian mobile number to international format.
///
/// Accepts the forms people actually type: `0912345678`, `912345678`,
/// and `+251912345678` (spaces and dashes are ignored). Returns the
/// `+251...` form, or null when the input is not a valid Ethiopian
/// mobile number (9 digits starting with 9 or 7 after the country
/// code).
String? normalizeEthiopianPhoneNumber(String input) {
  final digits = input.replaceAll(RegExp(r'[\s-]'), '');
  final national = digits.startsWith('+')
      ? digits
      : digits.startsWith('0')
          ? '+251${digits.substring(1)}'
          : '+251$digits';
  if (RegExp(r'^\+251[79]\d{8}$').hasMatch(national)) {
    return national;
  }
  return null;
}
