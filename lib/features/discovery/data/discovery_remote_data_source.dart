import '../../../core/network/api_client.dart';

class DiscoveryRemoteDataSource {
  const DiscoveryRemoteDataSource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> searchJobs(
    Map<String, dynamic> queryParameters, {
    String? token,
  }) {
    final query = queryParameters.isEmpty
        ? ''
        : '?${Uri(queryParameters: queryParameters).query}';
    return _client.get('/jobs$query', token: token);
  }

  Future<Map<String, dynamic>> getSuggestions(String q) {
    final query = Uri(queryParameters: {'q': q}).query;
    return _client.get('/jobs/suggestions?$query');
  }

  Future<List<Map<String, dynamic>>> getProvinces() =>
      _client.getList('/areas/provinces');

  Future<List<Map<String, dynamic>>> getCategories() =>
      _client.getList('/categories');
}
