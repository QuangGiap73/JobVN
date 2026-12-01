enum HomeGroupKey {
  featured('FEATURED'),
  urgent('URGENT'),
  newToday('NEW_TODAY'),
  weekend('WEEKEND'),
  unknown('UNKNOWN');

  const HomeGroupKey(this.apiValue);
  final String apiValue;

  static HomeGroupKey fromApi(String? value) => HomeGroupKey.values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => HomeGroupKey.unknown,
  );
}

enum JobWorkType {
  fullTime('FULL_TIME'),
  partTime('PART_TIME'),
  perTask('PER_TASK'),
  unknown('UNKNOWN');

  const JobWorkType(this.apiValue);
  final String apiValue;

  static JobWorkType fromApi(String? value) => JobWorkType.values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => JobWorkType.unknown,
  );
}

enum JobTermType {
  shortTerm('SHORT_TERM'),
  longTerm('LONG_TERM'),
  unknown('UNKNOWN');

  const JobTermType(this.apiValue);
  final String apiValue;

  static JobTermType fromApi(String? value) => JobTermType.values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => JobTermType.unknown,
  );
}

enum WageUnit {
  hour('HOUR'),
  session('SESSION'),
  day('DAY'),
  month('MONTH'),
  task('TASK'),
  unknown('UNKNOWN');

  const WageUnit(this.apiValue);
  final String apiValue;

  static WageUnit fromApi(String? value) => WageUnit.values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => WageUnit.unknown,
  );
}

enum JobScheduleMode {
  flexibleRecurring('FLEXIBLE_RECURRING'),
  fixedOneOff('FIXED_ONE_OFF'),
  unknown('UNKNOWN');

  const JobScheduleMode(this.apiValue);
  final String apiValue;

  static JobScheduleMode fromApi(String? value) =>
      JobScheduleMode.values.firstWhere(
        (item) => item.apiValue == value,
        orElse: () => JobScheduleMode.unknown,
      );
}

enum LocationPrecision {
  exactPublic('EXACT_PUBLIC'),
  approximate('APPROXIMATE'),
  unknown('UNKNOWN');

  const LocationPrecision(this.apiValue);
  final String apiValue;

  static LocationPrecision fromApi(String? value) =>
      LocationPrecision.values.firstWhere(
        (item) => item.apiValue == value,
        orElse: () => LocationPrecision.unknown,
      );
}

class HomeJobs {
  const HomeJobs({required this.groups});

  final List<HomeJobGroup> groups;

  HomeJobs copyWith({List<HomeJobGroup>? groups}) =>
      HomeJobs(groups: groups ?? this.groups);
}

class HomeJobGroup {
  const HomeJobGroup({
    required this.key,
    required this.total,
    required this.items,
  });

  final HomeGroupKey key;
  final int total;
  final List<JobCard> items;

  HomeJobGroup copyWith({
    HomeGroupKey? key,
    int? total,
    List<JobCard>? items,
  }) => HomeJobGroup(
    key: key ?? this.key,
    total: total ?? this.total,
    items: items ?? this.items,
  );
}

class JobCardEmployer {
  const JobCardEmployer({required this.id, this.displayName, this.logoUrl});

  final String id;
  final String? displayName;
  final String? logoUrl;
}

class JobCard {
  const JobCard({
    required this.id,
    required this.title,
    required this.employer,
    required this.workTypes,
    required this.urgent,
    required this.publishedAt,
    required this.expiringSoon,
    required this.sponsored,
    this.categoryName,
    this.provinceName,
    this.wardName,
    this.termType,
    this.wageMin,
    this.wageMax,
    this.wageAmount,
    this.wageUnit,
    this.scheduleMode,
    this.scheduleText,
    this.startAt,
    this.coverImageUrl,
    this.effectiveEndAt,
    this.locationPrecision,
    this.distanceKm,
    this.saved,
  });

  final String id;
  final String title;
  final String? categoryName;
  final JobCardEmployer employer;
  final String? provinceName;
  final String? wardName;
  final List<JobWorkType> workTypes;
  final JobTermType? termType;
  final bool urgent;
  final double? wageMin;
  final double? wageMax;
  final double? wageAmount;
  final WageUnit? wageUnit;
  final JobScheduleMode? scheduleMode;
  final String? scheduleText;
  final DateTime? startAt;
  final String? coverImageUrl;
  final DateTime publishedAt;
  final DateTime? effectiveEndAt;
  final bool expiringSoon;
  final LocationPrecision? locationPrecision;
  final double? distanceKm;
  final bool sponsored;
  final bool? saved;

  JobCard copyWith({
    String? id,
    String? title,
    String? categoryName,
    JobCardEmployer? employer,
    String? provinceName,
    String? wardName,
    List<JobWorkType>? workTypes,
    JobTermType? termType,
    bool? urgent,
    double? wageMin,
    double? wageMax,
    double? wageAmount,
    WageUnit? wageUnit,
    JobScheduleMode? scheduleMode,
    String? scheduleText,
    DateTime? startAt,
    String? coverImageUrl,
    DateTime? publishedAt,
    DateTime? effectiveEndAt,
    bool? expiringSoon,
    LocationPrecision? locationPrecision,
    double? distanceKm,
    bool? sponsored,
    bool? saved,
    bool clearSaved = false,
  }) => JobCard(
    id: id ?? this.id,
    title: title ?? this.title,
    categoryName: categoryName ?? this.categoryName,
    employer: employer ?? this.employer,
    provinceName: provinceName ?? this.provinceName,
    wardName: wardName ?? this.wardName,
    workTypes: workTypes ?? this.workTypes,
    termType: termType ?? this.termType,
    urgent: urgent ?? this.urgent,
    wageMin: wageMin ?? this.wageMin,
    wageMax: wageMax ?? this.wageMax,
    wageAmount: wageAmount ?? this.wageAmount,
    wageUnit: wageUnit ?? this.wageUnit,
    scheduleMode: scheduleMode ?? this.scheduleMode,
    scheduleText: scheduleText ?? this.scheduleText,
    startAt: startAt ?? this.startAt,
    coverImageUrl: coverImageUrl ?? this.coverImageUrl,
    publishedAt: publishedAt ?? this.publishedAt,
    effectiveEndAt: effectiveEndAt ?? this.effectiveEndAt,
    expiringSoon: expiringSoon ?? this.expiringSoon,
    locationPrecision: locationPrecision ?? this.locationPrecision,
    distanceKm: distanceKm ?? this.distanceKm,
    sponsored: sponsored ?? this.sponsored,
    saved: clearSaved ? null : saved ?? this.saved,
  );
}
