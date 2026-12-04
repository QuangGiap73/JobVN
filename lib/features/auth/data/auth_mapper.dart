import '../domain/auth_models.dart';

abstract final class AuthMapper {
  static Account account(Map<String, dynamic> json) => Account(
    id: json['id'].toString(),
    email: json['email'].toString(),
    fullName: json['fullName'].toString(),
    role: AccountRole.fromApi(json['role'].toString()),
    emailVerified: json['emailVerified'] == true,
    hasPassword: json['hasPassword'] == true,
    googleLinked: json['googleLinked'] == true,
  );

  static AuthResult result(Map<String, dynamic> json) {
    final userJson = json['user'];
    return AuthResult(
      status: AuthStatus.fromApi(json['status'].toString()),
      user: userJson is Map
          ? account(Map<String, dynamic>.from(userJson))
          : null,
      accessToken: json['accessToken']?.toString(),
      refreshToken: json['refreshToken']?.toString(),
      verificationToken: json['verificationToken']?.toString(),
      otpSent: json['otpSent'] == true,
      googleProfile: _googleProfile(json['googleProfile']),
    );
  }

  static GoogleProfile? _googleProfile(Object? value) {
    if (value is! Map) return null;
    final json = Map<String, dynamic>.from(value);
    return GoogleProfile(
      email: json['email']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
    );
  }
}
