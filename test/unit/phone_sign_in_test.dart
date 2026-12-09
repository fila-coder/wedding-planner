import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/core/utils/ethiopian_phone.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/app_user.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/user_role.dart';

void main() {
  test('Ethiopian numbers normalize to +251 form', () {
    expect(normalizeEthiopianPhoneNumber('0912345678'), '+251912345678');
    expect(normalizeEthiopianPhoneNumber('912345678'), '+251912345678');
    expect(normalizeEthiopianPhoneNumber('+251912345678'), '+251912345678');
    expect(normalizeEthiopianPhoneNumber('0712345678'), '+251712345678');
    expect(normalizeEthiopianPhoneNumber('0912 345 678'), '+251912345678');
    expect(normalizeEthiopianPhoneNumber('0912-345-678'), '+251912345678');
  });

  test('invalid numbers return null', () {
    expect(normalizeEthiopianPhoneNumber(''), isNull);
    expect(normalizeEthiopianPhoneNumber('091234567'), isNull);
    expect(normalizeEthiopianPhoneNumber('09123456789'), isNull);
    expect(normalizeEthiopianPhoneNumber('0812345678'), isNull);
    expect(normalizeEthiopianPhoneNumber('+252912345678'), isNull);
    expect(normalizeEthiopianPhoneNumber('abc'), isNull);
  });

  test('phone number round-trips on the user profile', () {
    const user = AppUser(
      uid: 'u1',
      email: '',
      role: UserRole.couple,
      phoneNumber: '+251912345678',
    );
    final restored = AppUser.fromMap(user.toMap());
    expect(restored.phoneNumber, '+251912345678');
    expect(restored.email, '');
    expect(user.copyWith(phoneNumber: '+251700000000').phoneNumber,
        '+251700000000');
  });
}
