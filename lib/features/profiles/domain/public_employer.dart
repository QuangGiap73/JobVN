import '../../home/domain/home_models.dart';

enum EmployerKind {
  individual('INDIVIDUAL'),
  householdBusiness('HOUSEHOLD_BUSINESS'),
  company('COMPANY'),
  organization('ORGANIZATION'),
  unknown('UNKNOWN');

  const EmployerKind(this.apiValue);
  final String apiValue;

  static EmployerKind fromApi(String? value) => EmployerKind.values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => EmployerKind.unknown,
  );
}

class PublicEmployer {
  const PublicEmployer({
    required this.id,
    required this.joinedAt,
    required this.emailVerified,
    required this.approvedJobCount,
    this.displayName,
    this.employerType,
    this.logoUrl,
    this.area,
    this.bio,
    this.industry,
    this.companySize,
    this.website,
    this.profileViewRate,
  });

  final String id;
  final String? displayName;
  final EmployerKind? employerType;
  final String? logoUrl;
  final String? area;
  final String? bio;
  final String? industry;
  final String? companySize;
  final String? website;
  final DateTime joinedAt;
  final bool emailVerified;
  final int approvedJobCount;
  final int? profileViewRate;
}

class EmployerFollowStatus {
  const EmployerFollowStatus({
    required this.following,
    required this.notifyNewJobs,
  });

  final bool following;
  final bool notifyNewJobs;
}

class EmployerJobsPage {
  const EmployerJobsPage({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  final List<JobCard> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
