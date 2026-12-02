import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/application_form.dart';
import '../domain/application_repository.dart';
import 'application_mapper.dart';
import 'application_remote_data_source.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  const ApplicationRepositoryImpl(this._remote, this._tokens);
  final ApplicationRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<ApplicationFormData> getForm(String jobId) async =>
      ApplicationMapper.form(await _remote.getForm(await _token(), jobId));

  @override
  Future<String> submit(SubmitApplicationInput input) async {
    final result = await _remote.submit(await _token(), input.toJson());
    return result['id']?.toString() ?? '';
  }

  Future<String> _token() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens.accessToken;
  }
}
