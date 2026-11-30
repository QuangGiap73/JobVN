import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/auth/data/auth_mapper.dart';
import 'package:job_vn/features/auth/domain/auth_models.dart';

void main() {
  test('maps authenticated response', () {
    final result = AuthMapper.result({
      'status': 'AUTHENTICATED',
      'accessToken': 'a',
      'refreshToken': 'r',
      'user': {
        'id': '1',
        'email': 'a@b.com',
        'fullName': 'Test',
        'role': 'JOB_SEEKER',
        'emailVerified': true,
        'hasPassword': true,
        'googleLinked': false,
      },
    });
    expect(result.status, AuthStatus.authenticated);
    expect(result.user?.role, AccountRole.jobSeeker);
    expect(result.accessToken, 'a');
  });
}
