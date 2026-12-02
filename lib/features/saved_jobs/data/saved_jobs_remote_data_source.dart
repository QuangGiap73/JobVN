import '../../../core/network/api_client.dart';

class SavedJobsRemoteDataSource {
  const SavedJobsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> list(
    String token, {
    required int page,
    required int limit,
  }) => _client.get('/seeker/saved-jobs?page=$page&limit=$limit', token: token);

  Future<void> remove(String token, String jobId) =>
      _client.delete('/seeker/saved-jobs/$jobId', token: token);

  Future<void> save(String token, String jobId) async {
    await _client.put('/seeker/saved-jobs/$jobId', token: token);
  }
}
