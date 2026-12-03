import '../domain/application_detail.dart';
import '../domain/my_application.dart';

abstract final class ApplicationDetailMapper {
  static ApplicationDetail fromJson(Map<String, dynamic> json) {
    final job = json['job'];
    final snapshot = _map(json['snapshot']);
    final cv = json['cv'];
    return ApplicationDetail(
      id: _string(json['id']) ?? '',
      jobId: _string(json['jobId']) ?? '',
      job: job is Map ? _job(Map<String, dynamic>.from(job)) : null,
      attemptNo: _int(json['attemptNo'], fallback: 1),
      contentVersion: _int(json['contentVersion']),
      status: ApplicationStatus.fromApi(json['status']),
      submittedAt: _date(json['submittedAt']) ?? DateTime(1970),
      viewedAt: _date(json['viewedAt']),
      assessedAt: _date(json['assessedAt']),
      editedAt: _date(json['editedAt']),
      snapshot: ApplicationSnapshot(
        fullName: _string(snapshot['fullName']) ?? '',
        phone: _string(snapshot['phone']) ?? '',
        contactEmail: _string(snapshot['contactEmail']) ?? '',
        skills: _list(
          snapshot['skills'],
        ).map((item) => '$item').toList(growable: false),
        experiences: _maps(snapshot['experiences']),
        educations: _maps(snapshot['educations']),
        availability: _maps(snapshot['availability']),
        intro: _string(snapshot['intro']),
      ),
      cv: cv is Map ? _cv(Map<String, dynamic>.from(cv)) : null,
      editable: json['editable'] == true,
      canReapply: json['canReapply'] == true,
      remainingAttempts: _int(json['remainingAttempts']),
    );
  }

  static ApplicationDetailJob _job(Map<String, dynamic> json) =>
      ApplicationDetailJob(
        id: _string(json['id']) ?? '',
        title: _string(json['title']) ?? 'Công việc không còn khả dụng',
        status: _string(json['status']) ?? '',
        employerName: _string(json['employerName']),
        employerLogoUrl: _string(json['employerLogoUrl']),
        wardName: _string(json['wardName']),
        provinceName: _string(json['provinceName']),
      );

  static ApplicationCv _cv(Map<String, dynamic> json) => ApplicationCv(
    name: _string(json['name']) ?? 'CV ứng tuyển',
    contentType: _string(json['contentType']) ?? '',
    sizeBytes: _int(json['sizeBytes']),
  );

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};
  static List<Object?> _list(Object? value) =>
      value is List ? List<Object?>.from(value) : const [];
  static List<Map<String, dynamic>> _maps(Object? value) => _list(value)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
  static String? _string(Object? value) => value == null ? null : '$value';
  static int _int(Object? value, {int fallback = 0}) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.tryParse('$value')?.toLocal();
}
