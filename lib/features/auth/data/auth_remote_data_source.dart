import '../../../core/network/api_client.dart';
import '../domain/auth_models.dart';
import 'auth_mapper.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._client);
  final ApiClient _client;

  Future<AuthResult> login(String email, String password) async =>
      AuthMapper.result(
        await _client.post(
          '/auth/login',
          data: {'email': email, 'password': password},
        ),
      );

  Future<AuthResult> register(RegistrationInput input) async =>
      AuthMapper.result(
        await _client.post(
          '/auth/register',
          data: {
            'role': input.role.apiValue,
            'fullName': input.fullName,
            'email': input.email,
            'password': input.password,
            'confirmPassword': input.confirmPassword,
            'dateOfBirth': _apiDate(input.dateOfBirth),
            'acceptTerms': input.acceptTerms,
          },
        ),
      );

  Future<AuthResult> loginWithGoogle(String idToken) async => AuthMapper.result(
    await _client.post('/auth/google', data: {'idToken': idToken}),
  );

  Future<AuthResult> registerWithGoogle(GoogleRegistrationInput input) async =>
      AuthMapper.result(
        await _client.post(
          '/auth/google/register',
          data: {
            'idToken': input.idToken,
            'role': input.role.apiValue,
            'fullName': input.fullName,
            'dateOfBirth': _apiDate(input.dateOfBirth),
            'acceptTerms': input.acceptTerms,
          },
        ),
      );

  Future<AuthResult> verifyEmail({
    required String email,
    required String code,
    String? verificationToken,
  }) async => AuthMapper.result(
    await _client.post(
      '/auth/verify-email',
      data: {
        'email': email,
        'code': code,
        'verificationToken': ?verificationToken,
      },
    ),
  );

  Future<void> resendVerification(String email) async {
    await _client.post('/auth/verify-email/resend', data: {'email': email});
  }

  Future<void> requestPasswordReset(String email) async {
    await _client.post('/auth/password/forgot', data: {'email': email});
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _client.post(
      '/auth/password/reset',
      data: {
        'email': email,
        'code': code,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
  }

  Future<void> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _client.post(
      '/auth/password/change',
      token: token,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
  }

  Future<void> requestPasswordSetup({required String token}) async {
    await _client.post('/auth/password/setup/request-otp', token: token);
  }

  Future<void> setupPassword({
    required String token,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _client.post(
      '/auth/password/setup',
      token: token,
      data: {
        'code': code,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
  }

  Future<Account> me(String token) async =>
      AuthMapper.account(await _client.get('/auth/me', token: token));

  Future<AuthResult> refresh(String refreshToken) async => AuthMapper.result(
    await _client.post('/auth/refresh', data: {'refreshToken': refreshToken}),
  );

  Future<void> logout(String refreshToken) async {
    await _client.post('/auth/logout', data: {'refreshToken': refreshToken});
  }

  String _apiDate(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
