import '../../../core/network/api_client.dart';

class JobMapRemoteDataSource {
  const JobMapRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> getMap(
    Map<String, dynamic> parameters, {
    String? token,
  }) {
    final query = Uri(queryParameters: parameters).query;
    return _client.get('/jobs/map?$query', token: token);
  }
}
