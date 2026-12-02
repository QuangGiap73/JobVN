import '../../../core/storage/token_storage.dart';
import '../domain/job_detail.dart';
import '../domain/job_detail_repository.dart';
import 'job_detail_mapper.dart';
import 'job_detail_remote_data_source.dart';

class JobDetailRepositoryImpl implements JobDetailRepository {
  const JobDetailRepositoryImpl(this._remote, this._tokens);
  final JobDetailRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<JobDetail> getDetail(
    String jobId, {
    double? latitude,
    double? longitude,
  }) async {
    final tokens = await _tokens.read();
    final json = await _remote.getDetail(
      jobId,
      token: tokens?.accessToken,
      latitude: latitude,
      longitude: longitude,
    );
    return JobDetailMapper.fromJson(json);
  }
}
