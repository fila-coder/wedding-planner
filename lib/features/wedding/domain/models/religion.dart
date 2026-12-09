/// Religious tradition for church/religious ceremonies.
/// Extensible configuration — do not hard-code as the only permanent set.
enum Religion {
  orthodox,
  protestant,
  islamic,
  other;

  String get firestoreValue {
    switch (this) {
      case Religion.orthodox:
        return 'orthodox';
      case Religion.protestant:
        return 'protestant';
      case Religion.islamic:
        return 'islamic';
      case Religion.other:
        return 'other';
    }
  }

  static Religion? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    switch (value) {
      case 'orthodox':
        return Religion.orthodox;
      case 'protestant':
        return Religion.protestant;
      case 'islamic':
        return Religion.islamic;
      case 'other':
        return Religion.other;
      default:
        return Religion.other;
    }
  }
}
