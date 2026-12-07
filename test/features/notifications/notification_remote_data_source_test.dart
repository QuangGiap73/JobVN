import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/core/network/api_client.dart';
import 'package:job_vn/features/notifications/data/notification_remote_data_source.dart';

void main() {
  test('registers and removes the current device FCM token', () async {
    final client = _RecordingApiClient();
    final remote = NotificationRemoteDataSource(client);

    await remote.registerFcmToken(
      token: 'access-token',
      accountId: 'account-id',
      fcmToken: 'fcm-token',
      platform: 'android',
    );
    await remote.unregisterFcmToken('access-token', 'account-id', 'fcm-token');

    expect(client.requests, [
      const _Request(
        method: 'POST',
        path: '/devices/fcm-tokens',
        data: {'token': 'fcm-token', 'platform': 'android'},
        token: 'access-token',
        headers: {'X-Notification-Account': 'account-id'},
      ),
      const _Request(
        method: 'DELETE',
        path: '/devices/fcm-tokens',
        data: {'token': 'fcm-token'},
        token: 'access-token',
        headers: {'X-Notification-Account': 'account-id'},
      ),
    ]);
  });
}

class _RecordingApiClient extends ApiClient {
  final List<_Request> requests = [];

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    requests.add(
      _Request(
        method: 'POST',
        path: path,
        data: data,
        token: token,
        headers: headers,
      ),
    );
    return const {};
  }

  @override
  Future<void> delete(
    String path, {
    Object? data,
    String? token,
    Map<String, String>? headers,
  }) async {
    requests.add(
      _Request(
        method: 'DELETE',
        path: path,
        data: data,
        token: token,
        headers: headers,
      ),
    );
  }
}

class _Request {
  const _Request({
    required this.method,
    required this.path,
    required this.data,
    required this.token,
    required this.headers,
  });

  final String method;
  final String path;
  final Object? data;
  final String? token;
  final Map<String, String>? headers;

  @override
  bool operator ==(Object other) =>
      other is _Request &&
      method == other.method &&
      path == other.path &&
      _mapsEqual(data, other.data) &&
      token == other.token &&
      _mapsEqual(headers, other.headers);

  @override
  int get hashCode => Object.hash(method, path, data, token, headers);

  static bool _mapsEqual(Object? left, Object? right) {
    if (left is Map && right is Map) {
      if (left.length != right.length) return false;
      return left.entries.every((entry) => right[entry.key] == entry.value);
    }
    return left == right;
  }
}
