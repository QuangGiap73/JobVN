import '../../../core/network/api_client.dart';

class NotificationRemoteDataSource {
  const NotificationRemoteDataSource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> getStatus(String token) =>
      _client.get('/notifications/status', token: token);
}
