import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/error/app_exception.dart';

class GoogleIdentityService {
  GoogleIdentityService({GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  Future<String?> authenticate() async {
    try {
      await (_initialization ??= _googleSignIn.initialize());
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AppException(
          message: 'Google không trả về mã xác thực. Vui lòng thử lại.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      if (error.code == GoogleSignInExceptionCode.clientConfigurationError ||
          error.code == GoogleSignInExceptionCode.providerConfigurationError) {
        throw const AppException(
          message:
              'Google Sign-In chưa được cấu hình đúng. Hãy kiểm tra SHA-1, SHA-256 và google-services.json.',
        );
      }
      throw const AppException(
        message: 'Không thể đăng nhập bằng Google. Vui lòng thử lại.',
      );
    }
  }
}
