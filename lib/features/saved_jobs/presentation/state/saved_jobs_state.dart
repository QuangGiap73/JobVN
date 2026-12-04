import '../../domain/saved_job.dart';
import '../../../home/domain/home_models.dart';

enum SavedJobsStatus { loading, success, refreshing, failure }

enum SavedJobsSort { newest, nearest, highestWage }

class SavedJobsFilter {
  const SavedJobsFilter({
    this.workTypes = const {},
    this.termTypes = const {},
    this.categories = const {},
    this.shifts = const {},
    this.maxDistanceKm,
    this.wageMin,
    this.wageMax,
    this.sort = SavedJobsSort.newest,
  });
  final Set<JobWorkType> workTypes;
  final Set<JobTermType> termTypes;
  final Set<String> categories;
  final Set<String> shifts;
  final double? maxDistanceKm;
  final double? wageMin;
  final double? wageMax;
  final SavedJobsSort sort;
  bool get active =>
      workTypes.isNotEmpty ||
      termTypes.isNotEmpty ||
      categories.isNotEmpty ||
      shifts.isNotEmpty ||
      maxDistanceKm != null ||
      wageMin != null ||
      wageMax != null ||
      sort != SavedJobsSort.newest;
}

class SavedJobsState {
  const SavedJobsState({
    this.status = SavedJobsStatus.loading,
    this.items = const [],
    this.total = 0,
    this.query = '',
    this.filter = const SavedJobsFilter(),
    this.removingIds = const {},
    this.errorMessage,
  });

  final SavedJobsStatus status;
  final List<SavedJob> items;
  final int total;
  final String query;
  final SavedJobsFilter filter;
  final Set<String> removingIds;
  final String? errorMessage;

  List<SavedJob> get visibleItems {
    final keyword = query.trim().toLowerCase();
    final filtered = items
        .where((item) {
          final job = item.job;
          if (job == null) return false;
          final matchesKeyword =
              keyword.isEmpty ||
              job.title.toLowerCase().contains(keyword) ||
              (job.employer.displayName ?? '').toLowerCase().contains(
                keyword,
              ) ||
              (job.wardName ?? '').toLowerCase().contains(keyword);
          if (!matchesKeyword) return false;
          if (filter.workTypes.isNotEmpty &&
              !job.workTypes.any(filter.workTypes.contains)) {
            return false;
          }
          if (filter.termTypes.isNotEmpty &&
              (job.termType == null ||
                  !filter.termTypes.contains(job.termType))) {
            return false;
          }
          if (filter.categories.isNotEmpty &&
              !filter.categories.any(
                (value) =>
                    (job.categoryName ?? '').toLowerCase().contains(value),
              )) {
            return false;
          }
          if (filter.shifts.isNotEmpty &&
              !filter.shifts.any(
                (value) =>
                    (job.scheduleText ?? '').toLowerCase().contains(value),
              )) {
            return false;
          }
          if (filter.maxDistanceKm != null &&
              (job.distanceKm == null ||
                  job.distanceKm! > filter.maxDistanceKm!)) {
            return false;
          }
          final jobMin = job.wageMin ?? job.wageAmount;
          final jobMax = job.wageMax ?? job.wageAmount;
          if (filter.wageMin != null &&
              (jobMax == null || jobMax < filter.wageMin!)) {
            return false;
          }
          if (filter.wageMax != null &&
              (jobMin == null || jobMin > filter.wageMax!)) {
            return false;
          }
          return true;
        })
        .toList(growable: true);
    switch (filter.sort) {
      case SavedJobsSort.newest:
        filtered.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      case SavedJobsSort.nearest:
        filtered.sort(
          (a, b) => (a.job?.distanceKm ?? double.infinity).compareTo(
            b.job?.distanceKm ?? double.infinity,
          ),
        );
      case SavedJobsSort.highestWage:
        filtered.sort(
          (a, b) => (b.job?.wageMax ?? b.job?.wageMin ?? 0).compareTo(
            a.job?.wageMax ?? a.job?.wageMin ?? 0,
          ),
        );
    }
    return List.unmodifiable(filtered);
  }

  SavedJobsState copyWith({
    SavedJobsStatus? status,
    List<SavedJob>? items,
    int? total,
    String? query,
    SavedJobsFilter? filter,
    Set<String>? removingIds,
    String? errorMessage,
    bool clearError = false,
  }) => SavedJobsState(
    status: status ?? this.status,
    items: items ?? this.items,
    total: total ?? this.total,
    query: query ?? this.query,
    filter: filter ?? this.filter,
    removingIds: removingIds ?? this.removingIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
