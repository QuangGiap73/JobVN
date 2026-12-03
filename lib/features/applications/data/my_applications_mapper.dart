import '../domain/my_application.dart';

abstract final class MyApplicationsMapper {
  static MyApplicationsPageData page(Map<String, dynamic> json) =>
      MyApplicationsPageData(
        items: _maps(json['items']).map(item).toList(growable: false),
        total: _int(json['total']),
        page: _int(json['page'], fallback: 1),
        totalPages: _int(json['totalPages'], fallback: 1),
        statusCounts: counts(_map(json['statusCounts'])),
      );

  static MyApplication item(Map<String, dynamic> json) {
    final job = json['job'];
    return MyApplication(
      id: _string(json['id']) ?? '',
      jobId: _string(json['jobId']) ?? '',
      job: job is Map ? _job(Map<String, dynamic>.from(job)) : null,
      attemptNo: _int(json['attemptNo'], fallback: 1),
      status: ApplicationStatus.fromApi(json['status']),
      submittedAt:
          DateTime.tryParse('${json['submittedAt']}') ?? DateTime(1970),
    );
  }

  static MyApplicationJob _job(Map<String, dynamic> json) => MyApplicationJob(
    id: _string(json['id']) ?? '',
    title: _string(json['title']) ?? 'Công việc không còn khả dụng',
    employerName: _string(json['employerName']),
    employerLogoUrl: _string(json['employerLogoUrl']),
  );

  static ApplicationStatusCounts counts(Map<String, dynamic> json) =>
      ApplicationStatusCounts(
        submitted: _int(json['SUBMITTED']),
        viewed: _int(json['VIEWED']),
        suitable: _int(json['SUITABLE']),
        unsuitable: _int(json['UNSUITABLE']),
      );

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};
  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false)
      : const [];
  static String? _string(Object? value) => value == null ? null : '$value';
  static int _int(Object? value, {int fallback = 0}) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
}
