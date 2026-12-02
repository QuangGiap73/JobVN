import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/saved_job.dart';
import '../domain/saved_jobs_repository.dart';
import 'saved_jobs_mapper.dart';
import 'saved_jobs_remote_data_source.dart';

class SavedJobsRepositoryImpl implements SavedJobsRepository {
  const SavedJobsRepositoryImpl(this._remote, this._tokens);

  final SavedJobsRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<SavedJobsPageData> list({int page = 1, int limit = 50}) async {
    final token = await _token();
    return SavedJobsMapper.page(
      await _remote.list(token, page: page, limit: limit),
    );
  }

  @override
  Future<void> remove(String jobId) async {
    final token = await _token();
    await _remote.remove(token, jobId);
  }

  @override
  Future<void> save(String jobId) async {
    final token = await _token();
    await _remote.save(token, jobId);
  }

  Future<String> _token() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens.accessToken;
  }
}
