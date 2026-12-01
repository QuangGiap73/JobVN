import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/seeker_profile.dart';
import '../domain/seeker_profile_repository.dart';
import 'seeker_profile_mapper.dart';
import 'seeker_profile_remote_data_source.dart';

class SeekerProfileRepositoryImpl implements SeekerProfileRepository {
  const SeekerProfileRepositoryImpl(this._remote, this._tokens);

  final SeekerProfileRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<SeekerProfileOverview> getOverview() async {
    final tokens = await _requireTokens();
    final json = await _remote.getOverview(tokens.accessToken);
    return SeekerProfileMapper.overview(json);
  }

  @override
  Future<SeekerProfileOverview> updateContactInformation(
    ContactInformationUpdate update,
  ) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateContactInformation(
      tokens.accessToken,
      update.toJson(),
    );
    return SeekerProfileMapper.overview(json);
  }

  Future<AuthTokens> _requireTokens() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens;
  }
}
