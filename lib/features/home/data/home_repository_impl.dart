import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/home_models.dart';
import '../domain/home_repository.dart';
import 'home_mapper.dart';
import 'home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._remote, this._tokens);

  final HomeRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<HomeJobs> getHome(HomeQuery query) async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return HomeMapper.homeJobs(
      await _remote.getHome(
        tokens.accessToken,
        latitude: query.hasCoordinates ? query.latitude : null,
        longitude: query.hasCoordinates ? query.longitude : null,
        radiusKm: query.hasCoordinates ? query.radiusKm : null,
      ),
    );
  }
}
