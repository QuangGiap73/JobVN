import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/auth/presentation/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('validates email', () {
      expect(AuthValidators.email('invalid'), isNotNull);
      expect(AuthValidators.email('user@example.com'), isNull);
    });
    test('validates password against API rule', () {
      expect(AuthValidators.password('onlyletters'), isNotNull);
      expect(AuthValidators.password('abc12345'), isNotNull);
      expect(AuthValidators.password('Abc1234!'), isNull);
    });
    test('requires user to be at least 18', () {
      final now = DateTime.now();
      expect(
        AuthValidators.dateOfBirth(DateTime(now.year - 17, now.month, now.day)),
        isNotNull,
      );
      expect(
        AuthValidators.dateOfBirth(DateTime(now.year - 18, now.month, now.day)),
        isNull,
      );
    });
  });
}
