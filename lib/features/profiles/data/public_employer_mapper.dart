import '../../home/data/home_mapper.dart';
import '../domain/public_employer.dart';

abstract final class PublicEmployerMapper {
  static PublicEmployer employer(Map<String, dynamic> json) => PublicEmployer(
    id: _string(json['id']) ?? '',
    displayName: _string(json['displayName']),
    employerType: json['employerType'] == null
        ? null
        : EmployerKind.fromApi('${json['employerType']}'),
    logoUrl: _string(json['logoUrl']),
    area: _string(json['area']),
    bio: _string(json['bio']),
    industry: _string(json['industry']),
    companySize: _string(json['companySize']),
    website: _string(json['website']),
    joinedAt:
        _date(json['joinedAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    emailVerified: json['emailVerified'] == true,
    approvedJobCount: _integer(json['approvedJobCount']),
    profileViewRate: _integerOrNull(json['profileViewRate']),
  );

  static EmployerFollowStatus followStatus(Map<String, dynamic> json) =>
      EmployerFollowStatus(
        following: json['following'] == true,
        notifyNewJobs: json['notifyNewJobs'] == true,
      );

  static EmployerJobsPage jobsPage(Map<String, dynamic> json) =>
      EmployerJobsPage(
        items: _maps(json['items']).map(HomeMapper.jobCard).toList(growable: false),
        total: _integer(json['total']),
        page: _integer(json['page'], fallback: 1),
        limit: _integer(json['limit'], fallback: 20),
        totalPages: _integer(json['totalPages'], fallback: 1),
      );

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(growable: false)
      : const [];

  static String? _string(Object? value) {
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }

  static int _integer(Object? value, {int fallback = 0}) => switch (value) {
    int number => number,
    num number => number.toInt(),
    _ => int.tryParse('$value') ?? fallback,
  };

  static int? _integerOrNull(Object? value) => switch (value) {
    null => null,
    int number => number,
    num number => number.toInt(),
    _ => int.tryParse('$value'),
  };

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.tryParse('$value');
}
