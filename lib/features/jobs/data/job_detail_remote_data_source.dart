import '../../../core/network/api_client.dart';

class JobDetailRemoteDataSource {
  const JobDetailRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> getDetail(
    String jobId, {
    String? token,
    double? latitude,
    double? longitude,
  }) {
    final params = <String, String>{
      if (latitude != null) 'lat': '$latitude',
      if (longitude != null) 'lng': '$longitude',
    };
    final query = params.isEmpty
        ? ''
        : '?${Uri(queryParameters: params).query}';
    return _client.get('/jobs/$jobId$query', token: token);
  }
}
