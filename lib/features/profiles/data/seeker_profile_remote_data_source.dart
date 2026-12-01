import '../../../core/network/api_client.dart';

class SeekerProfileRemoteDataSource {
  const SeekerProfileRemoteDataSource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> getOverview(String token) =>
      _client.get('/seeker-profile', token: token);

  Future<Map<String, dynamic>> updateContactInformation(
    String token,
    Map<String, dynamic> data,
  ) => _client.patch('/seeker-profile', token: token, data: data);
}
