import '../../../core/storage/token_storage.dart';
import '../../../core/error/app_exception.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import 'auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._tokens);
  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final result = await _remote.login(email, password);
    await _persist(result);
    return result;
  }

  @override
  Future<AuthResult> register(RegistrationInput input) async {
    final result = await _remote.register(input);
    await _persist(result);
    return result;
  }

  @override
  Future<AuthResult> loginWithGoogle(String idToken) async {
    final result = await _remote.loginWithGoogle(idToken);
    await _persist(result);
    return result;
  }

  @override
  Future<AuthResult> registerWithGoogle(GoogleRegistrationInput input) async {
    final result = await _remote.registerWithGoogle(input);
    await _persist(result);
    return result;
  }

  @override
  Future<AuthResult> verifyEmail({
    required String email,
    required String code,
    String? verificationToken,
  }) async {
    final result = await _remote.verifyEmail(
      email: email,
      code: code,
      verificationToken: verificationToken,
    );
    await _persist(result);
    return result;
  }

  @override
  Future<void> resendVerification(String email) =>
      _remote.resendVerification(email);

  @override
  Future<void> requestPasswordReset(String email) =>
      _remote.requestPasswordReset(email);

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) => _remote.resetPassword(
    email: email,
    code: code,
    newPassword: newPassword,
    confirmPassword: confirmPassword,
  );

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    await _remote.changePassword(
      token: tokens.accessToken,
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }

  @override
  Future<void> requestPasswordSetup() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    await _remote.requestPasswordSetup(token: tokens.accessToken);
  }

  @override
  Future<void> setupPassword({
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    await _remote.setupPassword(
      token: tokens.accessToken,
      code: code,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }

  @override
  Future<Account?> restoreSession() async {
    var stored = await _tokens.read();
    if (stored == null) return null;
    try {
      return await _remote.me(stored.accessToken);
    } catch (_) {
      try {
        final result = await _remote.refresh(stored.refreshToken);
        await _persist(result);
        stored = await _tokens.read();
        return stored == null ? null : _remote.me(stored.accessToken);
      } catch (_) {
        await _tokens.clear();
        return null;
      }
    }
  }

  @override
  Future<void> logout() async {
    final stored = await _tokens.read();
    try {
      if (stored != null) await _remote.logout(stored.refreshToken);
    } finally {
      await _tokens.clear();
    }
  }

  Future<void> _persist(AuthResult result) async {
    if (result.status == AuthStatus.authenticated &&
        result.accessToken != null &&
        result.refreshToken != null) {
      await _tokens.save(
        AuthTokens(
          accessToken: result.accessToken!,
          refreshToken: result.refreshToken!,
        ),
      );
    }
  }
}
