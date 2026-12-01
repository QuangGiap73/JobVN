import '../domain/seeker_profile.dart';

abstract final class SeekerProfileMapper {
  static SeekerProfileOverview overview(Map<String, dynamic> json) =>
      SeekerProfileOverview(
        fullName: json['fullName']?.toString() ?? '',
        avatarUrl: _nullableString(json['avatarUrl']),
        area: _nullableString(json['area']),
        address: _nullableString(json['address']),
        profileLink: _nullableString(json['profileLink']),
        phone: _nullableString(json['phone']),
        contactEmail: _nullableString(json['contactEmail']),
        zalo: _nullableString(json['zalo']),
        skills: _stringList(json['skills']),
        experiences: _experiences(json['experiences']),
        educations: _educations(json['educations']),
        availability: _availability(json['availability']),
      );

  static List<AvailabilityDay> _availability(Object? value) {
    if (value is! List) return const [];
    final result = <AvailabilityDay>[];
    for (final item in value.whereType<Map>()) {
      final json = Map<String, dynamic>.from(item);
      final day = WeekDay.fromApi(json['day']);
      if (day == null) continue;
      final slots = <AvailabilitySlot>{};
      if (json['slots'] is List) {
        for (final raw in json['slots'] as List) {
          final slot = AvailabilitySlot.fromApi(raw);
          if (slot != null) slots.add(slot);
        }
      }
      result.add(AvailabilityDay(day: day, slots: Set.unmodifiable(slots)));
    }
    return List.unmodifiable(result);
  }

  static List<Education> _educations(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => education(Map<String, dynamic>.from(item)))
            .toList(growable: false)
      : const [];

  static Education education(Map<String, dynamic> json) => Education(
    id: json['id']?.toString() ?? '',
    school: json['school']?.toString() ?? '',
    major: _nullableString(json['major']),
    status: EducationStatus.fromApi(json['status']),
    startYear: _nullableInt(json['startYear']),
    endYear: _nullableInt(json['endYear']),
  );

  static int? _nullableInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

  static List<WorkExperience> _experiences(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => experience(Map<String, dynamic>.from(item)))
            .toList(growable: false)
      : const [];

  static WorkExperience experience(Map<String, dynamic> json) => WorkExperience(
    id: json['id']?.toString() ?? '',
    position: json['position']?.toString() ?? '',
    workplace: _nullableString(json['workplace']),
    startMonth: _nullableString(json['startMonth']),
    endMonth: _nullableString(json['endMonth']),
    isCurrent: json['isCurrent'] == true,
    description: _nullableString(json['description']),
  );

  static List<String> _stringList(Object? value) => value is List
      ? value
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false)
      : const [];

  static String? _nullableString(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
