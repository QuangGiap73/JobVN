import '../../../core/network/api_client.dart';

class NotificationRemoteDataSource {
  const NotificationRemoteDataSource(this._client);

  final ApiClient _client;

  Map<String, String> _headers(String? accountId) => {
    if (accountId != null && accountId.isNotEmpty)
      'X-Notification-Account': accountId,
  };

  Future<Map<String, dynamic>> getStatus(String token, String? accountId) =>
      _client.get(
        '/notifications/status',
        token: token,
        headers: _headers(accountId),
      );

  Future<Map<String, dynamic>> getNotifications({
    required String token,
    required String? accountId,
    required int page,
    required int limit,
    required String filter,
  }) => _client.get(
    '/notifications',
    token: token,
    headers: _headers(accountId),
    queryParameters: {'page': page, 'limit': limit, 'filter': filter},
  );

  Future<Map<String, dynamic>> markRead(
    String token,
    String? accountId,
    String id,
  ) => _client.post(
    '/notifications/$id/read',
    token: token,
    headers: _headers(accountId),
  );

  Future<Map<String, dynamic>> markAllRead(String token, String? accountId) =>
      _client.post(
        '/notifications/read-all',
        token: token,
        headers: _headers(accountId),
      );

  Future<Map<String, dynamic>> getTarget(
    String token,
    String? accountId,
    String id,
  ) => _client.get(
    '/notifications/$id/target',
    token: token,
    headers: _headers(accountId),
  );

  Future<void> registerFcmToken({
    required String token,
    required String? accountId,
    required String fcmToken,
    required String platform,
  }) async {
    await _client.post(
      '/devices/fcm-tokens',
      token: token,
      headers: _headers(accountId),
      data: {'token': fcmToken, 'platform': platform},
    );
  }

  Future<void> unregisterFcmToken(
    String token,
    String? accountId,
    String fcmToken,
  ) => _client.delete(
    '/devices/fcm-tokens',
    data: {'token': fcmToken},
    token: token,
    headers: _headers(accountId),
  );
}
