import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/application_detail.dart';
import '../domain/application_detail_repository.dart';
import 'application_detail_mapper.dart';
import 'application_detail_remote_data_source.dart';

class ApplicationDetailRepositoryImpl implements ApplicationDetailRepository {
  const ApplicationDetailRepositoryImpl(this._remote, this._tokens);
  final ApplicationDetailRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<ApplicationDetail> getDetail(String applicationId) async {
    return ApplicationDetailMapper.fromJson(
      await _remote.getDetail(await _token(), applicationId),
    );
  }

  @override
  Future<ApplicationDetail> update(
    String applicationId,
    UpdateApplicationInput input,
  ) async => ApplicationDetailMapper.fromJson(
    await _remote.update(await _token(), applicationId, input.toJson()),
  );

  Future<String> _token() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens.accessToken;
  }
}
