enum ApplicationStatus {
  submitted('SUBMITTED'),
  viewed('VIEWED'),
  suitable('SUITABLE'),
  unsuitable('UNSUITABLE');

  const ApplicationStatus(this.apiValue);
  final String apiValue;

  static ApplicationStatus fromApi(Object? value) => values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => ApplicationStatus.submitted,
  );
}

enum ApplicationSort {
  newest('NEWEST'),
  oldest('OLDEST');

  const ApplicationSort(this.apiValue);
  final String apiValue;
}

class MyApplicationJob {
  const MyApplicationJob({
    required this.id,
    required this.title,
    this.employerName,
    this.employerLogoUrl,
  });
  final String id;
  final String title;
  final String? employerName;
  final String? employerLogoUrl;
}

class MyApplication {
  const MyApplication({
    required this.id,
    required this.jobId,
    required this.attemptNo,
    required this.status,
    required this.submittedAt,
    this.job,
  });
  final String id;
  final String jobId;
  final MyApplicationJob? job;
  final int attemptNo;
  final ApplicationStatus status;
  final DateTime submittedAt;
}

class ApplicationStatusCounts {
  const ApplicationStatusCounts({
    this.submitted = 0,
    this.viewed = 0,
    this.suitable = 0,
    this.unsuitable = 0,
  });
  final int submitted;
  final int viewed;
  final int suitable;
  final int unsuitable;
  int get total => submitted + viewed + suitable + unsuitable;

  int forStatus(ApplicationStatus? status) => switch (status) {
    ApplicationStatus.submitted => submitted,
    ApplicationStatus.viewed => viewed,
    ApplicationStatus.suitable => suitable,
    ApplicationStatus.unsuitable => unsuitable,
    null => total,
  };
}

class MyApplicationsPageData {
  const MyApplicationsPageData({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
    required this.statusCounts,
  });
  final List<MyApplication> items;
  final int total;
  final int page;
  final int totalPages;
  final ApplicationStatusCounts statusCounts;
}
