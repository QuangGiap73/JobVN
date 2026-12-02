import '../../home/data/home_mapper.dart';
import '../../home/domain/home_models.dart';
import '../domain/job_detail.dart';

abstract final class JobDetailMapper {
  static JobDetail fromJson(Map<String, dynamic> json) {
    final employer = json['employer'];
    final viewer = json['viewer'];
    return JobDetail(
      id: _string(json['id']) ?? '',
      publishedRevisionId: _string(json['publishedRevisionId']) ?? '',
      title: _string(json['title']) ?? 'Việc làm',
      categoryName: _string(json['categoryName']),
      description: _string(json['description']),
      requirements: _string(json['requirements']),
      benefits: _string(json['benefits']),
      employer: employer is Map
          ? HomeMapper.employer(Map<String, dynamic>.from(employer))
          : const JobCardEmployer(id: ''),
      workTypes: _list(
        json['workTypes'],
      ).map((item) => JobWorkType.fromApi('$item')).toList(growable: false),
      termType: json['termType'] == null
          ? null
          : JobTermType.fromApi('${json['termType']}'),
      urgent: json['urgent'] == true,
      provinceName: _string(json['provinceName']),
      wardName: _string(json['wardName']),
      workAddress: _string(json['workAddress']),
      locationPrecision: json['locationPrecision'] == null
          ? null
          : LocationPrecision.fromApi('${json['locationPrecision']}'),
      distanceKm: _double(json['distanceKm']),
      scheduleText: _string(json['scheduleText']),
      scheduleMode: json['scheduleMode'] == null
          ? null
          : JobScheduleMode.fromApi('${json['scheduleMode']}'),
      workIntervals: _maps(
        json['workIntervals'],
      ).map(_interval).whereType<JobWorkInterval>().toList(growable: false),
      wageMin: _double(json['wageMin']),
      wageMax: _double(json['wageMax']),
      wageAmount: _double(json['wageAmount']),
      wageUnit: json['wageUnit'] == null
          ? null
          : WageUnit.fromApi('${json['wageUnit']}'),
      headcount: _integerOrNull(json['headcount']),
      applicationDeadline: _date(json['applicationDeadline']),
      imageUrls: _list(json['imageUrls'])
          .map((item) => '$item')
          .where((item) => item.isNotEmpty)
          .toList(growable: false),
      acceptingApplications: json['acceptingApplications'] == true,
      publishedAt: _date(json['publishedAt']) ?? DateTime(1970),
      effectiveEndAt: _date(json['effectiveEndAt']),
      expiringSoon: json['expiringSoon'] == true,
      viewer: viewer is Map ? _viewer(Map<String, dynamic>.from(viewer)) : null,
    );
  }

  static JobViewer _viewer(Map<String, dynamic> json) {
    final latest = json['latestApplication'];
    return JobViewer(
      saved: json['saved'] == true,
      canApply: json['canApply'] == true,
      blocker: _string(json['blocker']),
      remainingAttempts: _integerOrNull(json['remainingAttempts']) ?? 0,
      latestApplicationId: latest is Map ? _string(latest['id']) : null,
    );
  }

  static JobWorkInterval? _interval(Map<String, dynamic> json) {
    final start = _date(json['startAt']);
    final end = _date(json['endAt']);
    return start == null || end == null
        ? null
        : JobWorkInterval(startAt: start, endAt: end);
  }

  static List<Object?> _list(Object? value) =>
      value is List ? List<Object?>.from(value) : const [];
  static List<Map<String, dynamic>> _maps(Object? value) => _list(value)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
  static String? _string(Object? value) => value == null ? null : '$value';
  static double? _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value');
  static int? _integerOrNull(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value');
  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.tryParse('$value');
}
