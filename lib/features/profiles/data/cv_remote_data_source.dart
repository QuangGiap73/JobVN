import 'dart:typed_data';

import '../../../core/network/api_client.dart';

class CvRemoteDataSource {
  const CvRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> list(String token) =>
      _client.get('/seeker-profile/cvs?page=1&limit=20', token: token);

  Future<Map<String, dynamic>> createUploadTicket(
    String token, {
    required String contentType,
    required int size,
  }) => _client.post(
    '/files/upload-urls',
    token: token,
    data: {'purpose': 'CV', 'contentType': contentType, 'size': size},
  );

  Future<void> uploadBytes(
    String uploadUrl,
    Uint8List bytes,
    Map<String, String> headers,
    void Function(int sent, int total) onProgress,
  ) => _client.putBytes(
    uploadUrl,
    bytes,
    headers: headers,
    onSendProgress: onProgress,
  );

  Future<Map<String, dynamic>> add(
    String token, {
    required String fileKey,
    required String name,
  }) => _client.post(
    '/seeker-profile/cvs',
    token: token,
    data: {'fileKey': fileKey, 'name': name},
  );

  Future<Map<String, dynamic>> rename(String token, String id, String name) =>
      _client.patch(
        '/seeker-profile/cvs/$id',
        token: token,
        data: {'name': name},
      );

  Future<void> delete(String token, String id) =>
      _client.delete('/seeker-profile/cvs/$id', token: token);

  Future<Map<String, dynamic>> downloadUrl(String token, String id) =>
      _client.get('/seeker-profile/cvs/$id/download-url', token: token);
}
