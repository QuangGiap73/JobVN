import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/my_application.dart';
import '../domain/my_applications_repository.dart';
import 'my_applications_mapper.dart';
import 'my_applications_remote_data_source.dart';

class MyApplicationsRepositoryImpl implements MyApplicationsRepository {
  const MyApplicationsRepositoryImpl(this._remote, this._tokens);
  final MyApplicationsRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<MyApplicationsPageData> list({
    required int page,
    int limit = 20,
    String query = '',
    ApplicationStatus? status,
    ApplicationSort sort = ApplicationSort.newest,
  }) async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return MyApplicationsMapper.page(
      await _remote.list(
        tokens.accessToken,
        page: page,
        limit: limit,
        query: query,
        status: status,
        sort: sort,
      ),
    );
  }
}
