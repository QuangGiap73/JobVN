import '../../../core/network/api_client.dart';

class SeekerProfileRemoteDataSource {
  const SeekerProfileRemoteDataSource(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> getOverview(String token) =>
      _client.get('/seeker-profile', token: token);

  Future<Map<String, dynamic>> updateBasicProfile(
    String token,
    Map<String, dynamic> data,
  ) => _client.patch('/seeker-profile', token: token, data: data);

  Future<Map<String, dynamic>> updateContactInformation(
    String token,
    Map<String, dynamic> data,
  ) => _client.patch('/seeker-profile', token: token, data: data);

  Future<Map<String, dynamic>> updateSkills(
    String token,
    Map<String, dynamic> data,
  ) => _client.patch('/seeker-profile', token: token, data: data);

  Future<Map<String, dynamic>> addExperience(
    String token,
    Map<String, dynamic> data,
  ) => _client.post('/seeker-profile/experiences', token: token, data: data);

  Future<Map<String, dynamic>> updateExperience(
    String token,
    String id,
    Map<String, dynamic> data,
  ) => _client.put('/seeker-profile/experiences/$id', token: token, data: data);

  Future<void> deleteExperience(String token, String id) =>
      _client.delete('/seeker-profile/experiences/$id', token: token);

  Future<Map<String, dynamic>> addEducation(
    String token,
    Map<String, dynamic> data,
  ) => _client.post('/seeker-profile/educations', token: token, data: data);

  Future<Map<String, dynamic>> updateEducation(
    String token,
    String id,
    Map<String, dynamic> data,
  ) => _client.put('/seeker-profile/educations/$id', token: token, data: data);

  Future<void> deleteEducation(String token, String id) =>
      _client.delete('/seeker-profile/educations/$id', token: token);

  Future<Map<String, dynamic>> updateAvailability(
    String token,
    Map<String, dynamic> data,
  ) => _client.patch('/seeker-profile', token: token, data: data);
}
