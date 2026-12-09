import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/user_role.dart';

void main() {
  group('UserRole', () {
    test('firestoreValue round-trip', () {
      for (final role in UserRole.values) {
        expect(UserRole.fromString(role.firestoreValue), role);
      }
    });

    test('unknown string defaults to couple', () {
      expect(UserRole.fromString(null), UserRole.couple);
      expect(UserRole.fromString('unknown'), UserRole.couple);
    });
  });
}
