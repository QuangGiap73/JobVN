import '../../domain/saved_job.dart';

enum SavedJobsStatus { loading, success, refreshing, failure }

class SavedJobsState {
  const SavedJobsState({
    this.status = SavedJobsStatus.loading,
    this.items = const [],
    this.total = 0,
    this.query = '',
    this.removingIds = const {},
    this.errorMessage,
  });

  final SavedJobsStatus status;
  final List<SavedJob> items;
  final int total;
  final String query;
  final Set<String> removingIds;
  final String? errorMessage;

  List<SavedJob> get visibleItems {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return items;
    return items
        .where((item) {
          final job = item.job;
          if (job == null) return false;
          return job.title.toLowerCase().contains(keyword) ||
              (job.employer.displayName ?? '').toLowerCase().contains(
                keyword,
              ) ||
              (job.wardName ?? '').toLowerCase().contains(keyword);
        })
        .toList(growable: false);
  }

  SavedJobsState copyWith({
    SavedJobsStatus? status,
    List<SavedJob>? items,
    int? total,
    String? query,
    Set<String>? removingIds,
    String? errorMessage,
    bool clearError = false,
  }) => SavedJobsState(
    status: status ?? this.status,
    items: items ?? this.items,
    total: total ?? this.total,
    query: query ?? this.query,
    removingIds: removingIds ?? this.removingIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
