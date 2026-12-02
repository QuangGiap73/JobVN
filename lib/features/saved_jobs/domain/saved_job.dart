import '../../home/domain/home_models.dart';

enum SavedJobAvailability {
  open('OPEN'),
  ended('ENDED'),
  unavailable('UNAVAILABLE');

  const SavedJobAvailability(this.apiValue);
  final String apiValue;

  static SavedJobAvailability fromApi(Object? value) => values.firstWhere(
    (item) => item.apiValue == value?.toString(),
    orElse: () => SavedJobAvailability.unavailable,
  );
}

class SavedJob {
  const SavedJob({
    required this.jobId,
    required this.savedAt,
    required this.availability,
    this.job,
  });

  final String jobId;
  final DateTime savedAt;
  final SavedJobAvailability availability;
  final JobCard? job;
}

class SavedJobsPageData {
  const SavedJobsPageData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  final List<SavedJob> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
}
