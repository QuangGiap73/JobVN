abstract final class AuthValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String value) {
    final input = value.trim();
    if (input.isEmpty) return 'Vui lòng nhập email.';
    if (!_email.hasMatch(input)) return 'Email không đúng định dạng.';
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Vui lòng nhập mật khẩu.';
    final isStrong =
        value.length >= 8 &&
        value.length <= 64 &&
        RegExp('[A-Z]').hasMatch(value) &&
        RegExp('[a-z]').hasMatch(value) &&
        RegExp(r'\d').hasMatch(value) &&
        RegExp(r'[^A-Za-z0-9]').hasMatch(value);
    if (!isStrong) {
      return 'Mật khẩu cần 8–64 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt.';
    }
    return null;
  }

  static String? fullName(String value) {
    final input = value.trim();
    if (input.isEmpty) return 'Vui lòng nhập họ và tên.';
    if (input.length > 100) return 'Họ tên không được vượt quá 100 ký tự.';
    return null;
  }

  static String? dateOfBirth(DateTime? value) {
    if (value == null) return 'Vui lòng chọn ngày sinh.';
    final now = DateTime.now();
    final cutoff = DateTime(now.year - 18, now.month, now.day);
    if (value.isAfter(cutoff)) return 'Bạn phải từ đủ 18 tuổi.';
    return null;
  }
}
