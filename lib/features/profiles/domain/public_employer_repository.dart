import 'public_employer.dart';

abstract interface class PublicEmployerRepository {
  Future<PublicEmployer> getEmployer(String employerId);
  Future<EmployerJobsPage> getEmployerJobs(
    String employerId, {
    int page = 1,
    int limit = 20,
  });
  Future<EmployerFollowStatus?> getFollowStatus(String employerId);
  Future<EmployerFollowStatus> setFollow(
    String employerId, {
    required bool notifyNewJobs,
  });
  Future<void> unfollow(String employerId);
}
