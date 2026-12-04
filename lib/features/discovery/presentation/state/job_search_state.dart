import '../../domain/search_models.dart';
import '../../../home/domain/home_models.dart';

enum JobSearchStatus { loading, success, failure }

class JobSearchState {
  const JobSearchState({
    this.status = JobSearchStatus.loading,
    this.query = '',
    this.location = const SearchLocationSelection.all(),
    this.items = const [],
    this.recentSearches = const [],
    this.total = 0,
    this.savingIds = const {},
    this.errorMessage,
  });

  final JobSearchStatus status;
  final String query;
  final SearchLocationSelection location;
  final List<JobCard> items;
  final List<String> recentSearches;
  final int total;
  final Set<String> savingIds;
  final String? errorMessage;

  bool get isLoading => status == JobSearchStatus.loading;

  JobSearchState copyWith({
    JobSearchStatus? status,
    String? query,
    SearchLocationSelection? location,
    List<JobCard>? items,
    List<String>? recentSearches,
    int? total,
    Set<String>? savingIds,
    String? errorMessage,
    bool clearError = false,
  }) => JobSearchState(
    status: status ?? this.status,
    query: query ?? this.query,
    location: location ?? this.location,
    items: items ?? this.items,
    recentSearches: recentSearches ?? this.recentSearches,
    total: total ?? this.total,
    savingIds: savingIds ?? this.savingIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
