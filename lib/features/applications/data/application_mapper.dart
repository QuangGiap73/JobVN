import '../domain/application_form.dart';

abstract final class ApplicationMapper {
  static ApplicationFormData form(Map<String, dynamic> json) {
    final job = _map(json['job']);
    final prefill = _map(json['prefill']);
    final limits = _map(json['limits']);
    final latest = _map(json['latestApplication']);
    return ApplicationFormData(
      job: ApplicationJobSummary(
        id: _string(job['id']) ?? '',
        title: _string(job['title']) ?? 'Việc làm',
        employerName: _string(job['employerName']),
        employerLogoUrl: _string(job['employerLogoUrl']),
      ),
      jobRevisionId: _string(json['jobRevisionId']) ?? '',
      canApply: json['canApply'] == true,
      blocker: _string(json['blocker']),
      previousApplicationId: _string(latest['id']),
      prefill: ApplicationPrefill(
        fullName: _string(prefill['fullName']) ?? '',
        phone: _string(prefill['phone']),
        contactEmail: _string(prefill['contactEmail']),
        skills: _list(prefill['skills']).map((item) => '$item').toList(),
        experiences: _maps(prefill['experiences']),
        educations: _maps(prefill['educations']),
        availability: _maps(prefill['availability']),
      ),
      maxIntroLength: _integer(limits['maxIntroLength'], fallback: 1000),
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};
  static List<Object?> _list(Object? value) =>
      value is List ? List<Object?>.from(value) : const [];
  static List<Map<String, dynamic>> _maps(Object? value) => _list(value)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
  static String? _string(Object? value) {
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }

  static int _integer(Object? value, {required int fallback}) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
}
