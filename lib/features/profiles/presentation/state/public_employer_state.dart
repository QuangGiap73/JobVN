import '../../../home/domain/home_models.dart';
import '../../domain/public_employer.dart';

enum PublicEmployerStatus { loading, ready, failure }

enum PublicEmployerTab { about, jobs }

class PublicEmployerState {
  const PublicEmployerState({
    this.status = PublicEmployerStatus.loading,
    this.tab = PublicEmployerTab.about,
    this.employer,
    this.followStatus,
    this.jobs = const [],
    this.jobsTotal = 0,
    this.jobsPage = 1,
    this.jobsTotalPages = 1,
    this.loadingMoreJobs = false,
    this.mutatingFollow = false,
    this.savingJobIds = const {},
    this.errorMessage,
    this.actionMessage,
  });

  final PublicEmployerStatus status;
  final PublicEmployerTab tab;
  final PublicEmployer? employer;
  final EmployerFollowStatus? followStatus;
  final List<JobCard> jobs;
  final int jobsTotal;
  final int jobsPage;
  final int jobsTotalPages;
  final bool loadingMoreJobs;
  final bool mutatingFollow;
  final Set<String> savingJobIds;
  final String? errorMessage;
  final String? actionMessage;

  bool get hasMoreJobs => jobsPage < jobsTotalPages;
  bool get isFollowing => followStatus?.following == true;
  bool get notifyNewJobs => followStatus?.notifyNewJobs == true;

  PublicEmployerState copyWith({
    PublicEmployerStatus? status,
    PublicEmployerTab? tab,
    PublicEmployer? employer,
    EmployerFollowStatus? followStatus,
    List<JobCard>? jobs,
    int? jobsTotal,
    int? jobsPage,
    int? jobsTotalPages,
    bool? loadingMoreJobs,
    bool? mutatingFollow,
    Set<String>? savingJobIds,
    String? errorMessage,
    String? actionMessage,
    bool clearFollowStatus = false,
    bool clearError = false,
    bool clearActionMessage = false,
  }) => PublicEmployerState(
    status: status ?? this.status,
    tab: tab ?? this.tab,
    employer: employer ?? this.employer,
    followStatus: clearFollowStatus
        ? null
        : followStatus ?? this.followStatus,
    jobs: jobs ?? this.jobs,
    jobsTotal: jobsTotal ?? this.jobsTotal,
    jobsPage: jobsPage ?? this.jobsPage,
    jobsTotalPages: jobsTotalPages ?? this.jobsTotalPages,
    loadingMoreJobs: loadingMoreJobs ?? this.loadingMoreJobs,
    mutatingFollow: mutatingFollow ?? this.mutatingFollow,
    savingJobIds: savingJobIds ?? this.savingJobIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    actionMessage: clearActionMessage
        ? null
        : actionMessage ?? this.actionMessage,
  );
}
