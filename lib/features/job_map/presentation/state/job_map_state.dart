import '../../../home/domain/home_models.dart';
import '../../domain/job_map_models.dart';

enum JobMapStatus { initial, loading, success, failure }

class JobMapState {
  const JobMapState({
    this.status = JobMapStatus.initial,
    this.keyword = '',
    this.radiusKm = 5,
    this.points = const [],
    this.clusters = const [],
    this.jobs = const [],
    this.total = 0,
    this.mapPointCount = 0,
    this.needsAreaSearch = false,
    this.savingIds = const {},
    this.errorMessage,
  });

  final JobMapStatus status;
  final String keyword;
  final int radiusKm;
  final List<JobMapPoint> points;
  final List<JobMapCluster> clusters;
  final List<JobCard> jobs;
  final int total;
  final int mapPointCount;
  final bool needsAreaSearch;
  final Set<String> savingIds;
  final String? errorMessage;

  bool get hasData =>
      points.isNotEmpty || clusters.isNotEmpty || jobs.isNotEmpty;

  JobMapState copyWith({
    JobMapStatus? status,
    String? keyword,
    int? radiusKm,
    List<JobMapPoint>? points,
    List<JobMapCluster>? clusters,
    List<JobCard>? jobs,
    int? total,
    int? mapPointCount,
    bool? needsAreaSearch,
    Set<String>? savingIds,
    String? errorMessage,
    bool clearError = false,
  }) => JobMapState(
    status: status ?? this.status,
    keyword: keyword ?? this.keyword,
    radiusKm: radiusKm ?? this.radiusKm,
    points: points ?? this.points,
    clusters: clusters ?? this.clusters,
    jobs: jobs ?? this.jobs,
    total: total ?? this.total,
    mapPointCount: mapPointCount ?? this.mapPointCount,
    needsAreaSearch: needsAreaSearch ?? this.needsAreaSearch,
    savingIds: savingIds ?? this.savingIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
