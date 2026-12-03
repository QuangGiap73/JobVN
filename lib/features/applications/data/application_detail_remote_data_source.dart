import '../../../core/network/api_client.dart';

class ApplicationDetailRemoteDataSource {
  const ApplicationDetailRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> getDetail(String token, String applicationId) =>
      _client.get('/seeker/applications/$applicationId', token: token);

  Future<Map<String, dynamic>> update(
    String token,
    String applicationId,
    Map<String, dynamic> data,
  ) => _client.put(
    '/seeker/applications/$applicationId',
    token: token,
    data: data,
  );
}
