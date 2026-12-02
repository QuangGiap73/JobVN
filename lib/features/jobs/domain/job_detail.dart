import '../../home/domain/home_models.dart';

class JobWorkInterval {
  const JobWorkInterval({required this.startAt, required this.endAt});
  final DateTime startAt;
  final DateTime endAt;
}

class JobViewer {
  const JobViewer({
    required this.saved,
    required this.canApply,
    required this.remainingAttempts,
    this.blocker,
    this.latestApplicationId,
  });

  final bool saved;
  final bool canApply;
  final int remainingAttempts;
  final String? blocker;
  final String? latestApplicationId;
}

class JobDetail {
  const JobDetail({
    required this.id,
    required this.publishedRevisionId,
    required this.title,
    required this.employer,
    required this.workTypes,
    required this.workIntervals,
    required this.imageUrls,
    required this.acceptingApplications,
    required this.urgent,
    required this.publishedAt,
    required this.expiringSoon,
    this.categoryName,
    this.description,
    this.requirements,
    this.benefits,
    this.termType,
    this.provinceName,
    this.wardName,
    this.workAddress,
    this.locationPrecision,
    this.distanceKm,
    this.scheduleText,
    this.scheduleMode,
    this.wageMin,
    this.wageMax,
    this.wageAmount,
    this.wageUnit,
    this.headcount,
    this.applicationDeadline,
    this.effectiveEndAt,
    this.viewer,
  });

  final String id;
  final String publishedRevisionId;
  final String title;
  final String? categoryName;
  final String? description;
  final String? requirements;
  final String? benefits;
  final JobCardEmployer employer;
  final List<JobWorkType> workTypes;
  final JobTermType? termType;
  final bool urgent;
  final String? provinceName;
  final String? wardName;
  final String? workAddress;
  final LocationPrecision? locationPrecision;
  final double? distanceKm;
  final String? scheduleText;
  final JobScheduleMode? scheduleMode;
  final List<JobWorkInterval> workIntervals;
  final double? wageMin;
  final double? wageMax;
  final double? wageAmount;
  final WageUnit? wageUnit;
  final int? headcount;
  final DateTime? applicationDeadline;
  final List<String> imageUrls;
  final bool acceptingApplications;
  final DateTime publishedAt;
  final DateTime? effectiveEndAt;
  final bool expiringSoon;
  final JobViewer? viewer;
}
