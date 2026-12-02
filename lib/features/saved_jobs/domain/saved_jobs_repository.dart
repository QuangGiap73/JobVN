import 'saved_job.dart';

abstract interface class SavedJobsRepository {
  Future<SavedJobsPageData> list({int page = 1, int limit = 50});
  Future<void> save(String jobId);
  Future<void> remove(String jobId);
}
