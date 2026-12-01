import '../domain/seeker_profile.dart';

abstract final class SeekerProfileMapper {
  static SeekerProfileOverview overview(Map<String, dynamic> json) =>
      SeekerProfileOverview(
        fullName: json['fullName']?.toString() ?? '',
        avatarUrl: _nullableString(json['avatarUrl']),
        area: _nullableString(json['area']),
        phone: _nullableString(json['phone']),
        contactEmail: _nullableString(json['contactEmail']),
        zalo: _nullableString(json['zalo']),
      );

  static String? _nullableString(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
