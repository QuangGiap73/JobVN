import '../../../core/network/api_client.dart';

class HomeRemoteDataSource {
  const HomeRemoteDataSource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> getHome(
    String token, {
    double? latitude,
    double? longitude,
    int? radiusKm,
  }) {
    final parameters = <String, String>{
      if (latitude != null) 'lat': '$latitude',
      if (longitude != null) 'lng': '$longitude',
      if (radiusKm != null) 'radiusKm': '$radiusKm',
    };
    final query = parameters.isEmpty
        ? ''
        : '?${Uri(queryParameters: parameters).query}';
    return _client.get('/jobs/home$query', token: token);
  }
}
