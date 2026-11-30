import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;
}

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  static const _accessKey = 'auth_access_token';
  static const _refreshKey = 'auth_refresh_token';
  final FlutterSecureStorage _storage;
  Future<void> save(AuthTokens tokens) => Future.wait([
    _storage.write(key: _accessKey, value: tokens.accessToken),
    _storage.write(key: _refreshKey, value: tokens.refreshToken),
  ]);
  Future<AuthTokens?> read() async {
    final values = await Future.wait([
      _storage.read(key: _accessKey),
      _storage.read(key: _refreshKey),
    ]);
    if (values[0] == null || values[1] == null) return null;
    return AuthTokens(accessToken: values[0]!, refreshToken: values[1]!);
  }

  Future<void> clear() => _storage.deleteAll();
}
