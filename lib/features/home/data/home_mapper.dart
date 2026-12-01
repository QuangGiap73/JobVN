import '../domain/home_models.dart';

abstract final class HomeMapper {
  static HomeJobs homeJobs(Map<String, dynamic> json) => HomeJobs(
    groups: _maps(json['groups']).map(homeGroup).toList(growable: false),
  );

  static HomeJobGroup homeGroup(Map<String, dynamic> json) => HomeJobGroup(
    key: HomeGroupKey.fromApi(_string(json['key'])),
    total: _integer(json['total']),
    items: _maps(json['items']).map(jobCard).toList(growable: false),
  );

  static JobCard jobCard(Map<String, dynamic> json) {
    final employerJson = json['employer'];
    return JobCard(
      id: _string(json['id']) ?? '',
      title: _string(json['title']) ?? '',
      categoryName: _string(json['categoryName']),
      employer: employerJson is Map
          ? employer(Map<String, dynamic>.from(employerJson))
          : const JobCardEmployer(id: ''),
      provinceName: _string(json['provinceName']),
      wardName: _string(json['wardName']),
      workTypes: _values(json['workTypes'])
          .map((value) => JobWorkType.fromApi(value.toString()))
          .toList(growable: false),
      termType: _nullableEnum(json['termType'], JobTermType.fromApi),
      urgent: json['urgent'] == true,
      wageMin: _double(json['wageMin']),
      wageMax: _double(json['wageMax']),
      wageAmount: _double(json['wageAmount']),
      wageUnit: _nullableEnum(json['wageUnit'], WageUnit.fromApi),
      scheduleMode: _nullableEnum(
        json['scheduleMode'],
        JobScheduleMode.fromApi,
      ),
      scheduleText: _string(json['scheduleText']),
      startAt: _date(json['startAt']),
      coverImageUrl: _string(json['coverImageUrl']),
      publishedAt:
          _date(json['publishedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      effectiveEndAt: _date(json['effectiveEndAt']),
      expiringSoon: json['expiringSoon'] == true,
      locationPrecision: _nullableEnum(
        json['locationPrecision'],
        LocationPrecision.fromApi,
      ),
      distanceKm: _double(json['distanceKm']),
      sponsored: json['sponsored'] == true,
      saved: json['saved'] is bool ? json['saved'] as bool : null,
    );
  }

  static JobCardEmployer employer(Map<String, dynamic> json) => JobCardEmployer(
    id: _string(json['id']) ?? '',
    displayName: _string(json['displayName']),
    logoUrl: _string(json['logoUrl']),
  );

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false)
      : const [];

  static List<Object?> _values(Object? value) =>
      value is List ? List<Object?>.from(value) : const [];

  static String? _string(Object? value) => value == null ? null : '$value';

  static int _integer(Object? value) => switch (value) {
    int number => number,
    num number => number.toInt(),
    _ => int.tryParse('$value') ?? 0,
  };

  static double? _double(Object? value) => switch (value) {
    null => null,
    num number => number.toDouble(),
    _ => double.tryParse('$value'),
  };

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.tryParse('$value');

  static T? _nullableEnum<T>(Object? value, T Function(String? value) parser) =>
      value == null ? null : parser('$value');
}
