import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/public_employer.dart';
import '../domain/public_employer_repository.dart';
import 'public_employer_mapper.dart';
import 'public_employer_remote_data_source.dart';

class PublicEmployerRepositoryImpl implements PublicEmployerRepository {
  const PublicEmployerRepositoryImpl(this._remote, this._tokens);
  final PublicEmployerRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<PublicEmployer> getEmployer(String employerId) async =>
      PublicEmployerMapper.employer(await _remote.getEmployer(employerId));

  @override
  Future<EmployerJobsPage> getEmployerJobs(
    String employerId, {
    int page = 1,
    int limit = 20,
  }) async {
    final tokens = await _tokens.read();
    final json = await _remote.getEmployerJobs(
      employerId,
      page: page,
      limit: limit,
      token: tokens?.accessToken,
    );
    return PublicEmployerMapper.jobsPage(json);
  }

  @override
  Future<EmployerFollowStatus?> getFollowStatus(String employerId) async {
    final tokens = await _tokens.read();
    if (tokens == null) return null;
    try {
      return PublicEmployerMapper.followStatus(
        await _remote.getFollowStatus(tokens.accessToken, employerId),
      );
    } on AppException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) return null;
      rethrow;
    }
  }

  @override
  Future<EmployerFollowStatus> setFollow(
    String employerId, {
    required bool notifyNewJobs,
  }) async => PublicEmployerMapper.followStatus(
    await _remote.setFollow(
      await _requireToken(),
      employerId,
      notifyNewJobs: notifyNewJobs,
    ),
  );

  @override
  Future<void> unfollow(String employerId) async =>
      _remote.unfollow(await _requireToken(), employerId);

  Future<String> _requireToken() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Vui lòng đăng nhập để theo dõi.');
    }
    return tokens.accessToken;
  }
}
