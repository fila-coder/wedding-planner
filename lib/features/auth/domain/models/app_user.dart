import 'user_role.dart';

/// Domain model for an authenticated application user.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
    this.phoneNumber,
    this.createdAt,
  });

  final String uid;
  final String email;
  final UserRole role;
  final String? displayName;

  /// Verified phone number in `+251...` form, when the user signed
  /// in with a phone number. Null for email and Google accounts.
  final String? phoneNumber;
  final DateTime? createdAt;

  AppUser copyWith({
    String? uid,
    String? email,
    UserRole? role,
    String? displayName,
    String? phoneNumber,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role.firestoreValue,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: UserRole.fromString(map['role'] as String?),
      displayName: map['displayName'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }

  @override
  String toString() =>
      'AppUser(uid: $uid, email: $email, role: $role, displayName: $displayName, phoneNumber: $phoneNumber)';
}
