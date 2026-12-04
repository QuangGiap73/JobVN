import '../../../core/storage/token_storage.dart';
import '../domain/job_map_models.dart';
import '../domain/job_map_repository.dart';
import 'job_map_mapper.dart';
import 'job_map_remote_data_source.dart';

class JobMapRepositoryImpl implements JobMapRepository {
  const JobMapRepositoryImpl(this._remote, this._tokens);
  final JobMapRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<JobMapResult> getMap(JobMapQuery query) async {
    final tokens = await _tokens.read();
    return JobMapMapper.result(
      await _remote.getMap(
        query.toQueryParameters(),
        token: tokens?.accessToken,
      ),
    );
  }
}
