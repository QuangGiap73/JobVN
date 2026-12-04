import 'job_map_models.dart';

abstract interface class JobMapRepository {
  Future<JobMapResult> getMap(JobMapQuery query);
}
