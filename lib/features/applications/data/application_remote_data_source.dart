import '../../../core/network/api_client.dart';

class ApplicationRemoteDataSource {
  const ApplicationRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> getForm(String token, String jobId) =>
      _client.get(
        '/seeker/application-form?${Uri(queryParameters: {'jobId': jobId}).query}',
        token: token,
      );

  Future<Map<String, dynamic>> submit(
    String token,
    Map<String, dynamic> data,
  ) => _client.post('/seeker/applications', token: token, data: data);
}
