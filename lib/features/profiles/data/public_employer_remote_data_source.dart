import '../../../core/network/api_client.dart';

class PublicEmployerRemoteDataSource {
  const PublicEmployerRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> getEmployer(String employerId) =>
      _client.get('/employers/${Uri.encodeComponent(employerId)}');

  Future<Map<String, dynamic>> getEmployerJobs(
    String employerId, {
    int page = 1,
    int limit = 20,
    String? token,
  }) {
    final query = Uri(
      queryParameters: {
        'employerId': employerId,
        'page': '$page',
        'limit': '$limit',
      },
    ).query;
    return _client.get('/jobs?$query', token: token);
  }

  Future<Map<String, dynamic>> getFollowStatus(
    String token,
    String employerId,
  ) => _client.get(
    '/seeker/followed-employers/${Uri.encodeComponent(employerId)}',
    token: token,
  );

  Future<Map<String, dynamic>> setFollow(
    String token,
    String employerId, {
    required bool notifyNewJobs,
  }) => _client.put(
    '/seeker/followed-employers/${Uri.encodeComponent(employerId)}',
    token: token,
    data: {'notifyNewJobs': notifyNewJobs},
  );

  Future<void> unfollow(String token, String employerId) => _client.delete(
    '/seeker/followed-employers/${Uri.encodeComponent(employerId)}',
    token: token,
  );
}
