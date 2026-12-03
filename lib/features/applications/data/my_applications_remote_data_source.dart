import '../../../core/network/api_client.dart';
import '../domain/my_application.dart';

class MyApplicationsRemoteDataSource {
  const MyApplicationsRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> list(
    String token, {
    required int page,
    required int limit,
    required String query,
    required ApplicationStatus? status,
    required ApplicationSort sort,
  }) {
    final params = <String, String>{
      'page': '$page',
      'limit': '$limit',
      'sort': sort.apiValue,
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (status != null) 'status': status.apiValue,
    };
    return _client.get(
      '/seeker/applications?${Uri(queryParameters: params).query}',
      token: token,
    );
  }
}
