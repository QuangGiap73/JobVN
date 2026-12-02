import 'job_detail.dart';

abstract interface class JobDetailRepository {
  Future<JobDetail> getDetail(
    String jobId, {
    double? latitude,
    double? longitude,
  });
}
