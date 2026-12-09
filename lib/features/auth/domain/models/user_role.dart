/// Application user roles.
/// Extensible — add new roles without rewriting architecture.
enum UserRole {
  couple,
  vendor,
  admin;

  String get firestoreValue {
    switch (this) {
      case UserRole.couple:
        return 'couple';
      case UserRole.vendor:
        return 'vendor';
      case UserRole.admin:
        return 'admin';
    }
  }

  static UserRole fromString(String? value) {
    switch (value) {
      case 'vendor':
        return UserRole.vendor;
      case 'admin':
        return UserRole.admin;
      case 'couple':
      default:
        return UserRole.couple;
    }
  }
}
