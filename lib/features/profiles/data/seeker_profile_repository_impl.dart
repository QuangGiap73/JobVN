import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/seeker_profile.dart';
import '../domain/seeker_profile_repository.dart';
import 'seeker_profile_mapper.dart';
import 'seeker_profile_remote_data_source.dart';

class SeekerProfileRepositoryImpl implements SeekerProfileRepository {
  const SeekerProfileRepositoryImpl(this._remote, this._tokens);

  final SeekerProfileRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<SeekerProfileOverview> getOverview() async {
    final tokens = await _requireTokens();
    final json = await _remote.getOverview(tokens.accessToken);
    return SeekerProfileMapper.overview(json);
  }

  @override
  Future<SeekerProfileOverview> updateBasicProfile(
    BasicProfileUpdate update,
  ) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateBasicProfile(
      tokens.accessToken,
      update.toJson(),
    );
    return SeekerProfileMapper.overview(json);
  }

  @override
  Future<SeekerProfileOverview> updateContactInformation(
    ContactInformationUpdate update,
  ) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateContactInformation(
      tokens.accessToken,
      update.toJson(),
    );
    return SeekerProfileMapper.overview(json);
  }

  @override
  Future<SeekerProfileOverview> updateSkills(SkillsUpdate update) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateSkills(
      tokens.accessToken,
      update.toJson(),
    );
    return SeekerProfileMapper.overview(json);
  }

  @override
  Future<WorkExperience> addExperience(SaveExperienceInput input) async {
    final tokens = await _requireTokens();
    final json = await _remote.addExperience(
      tokens.accessToken,
      input.toJson(),
    );
    return SeekerProfileMapper.experience(json);
  }

  @override
  Future<WorkExperience> updateExperience(
    String id,
    SaveExperienceInput input,
  ) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateExperience(
      tokens.accessToken,
      id,
      input.toJson(),
    );
    return SeekerProfileMapper.experience(json);
  }

  @override
  Future<void> deleteExperience(String id) async {
    final tokens = await _requireTokens();
    await _remote.deleteExperience(tokens.accessToken, id);
  }

  @override
  Future<Education> addEducation(SaveEducationInput input) async {
    final tokens = await _requireTokens();
    final json = await _remote.addEducation(tokens.accessToken, input.toJson());
    return SeekerProfileMapper.education(json);
  }

  @override
  Future<Education> updateEducation(String id, SaveEducationInput input) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateEducation(
      tokens.accessToken,
      id,
      input.toJson(),
    );
    return SeekerProfileMapper.education(json);
  }

  @override
  Future<void> deleteEducation(String id) async {
    final tokens = await _requireTokens();
    await _remote.deleteEducation(tokens.accessToken, id);
  }

  @override
  Future<SeekerProfileOverview> updateAvailability(
    AvailabilityUpdate update,
  ) async {
    final tokens = await _requireTokens();
    final json = await _remote.updateAvailability(
      tokens.accessToken,
      update.toJson(),
    );
    return SeekerProfileMapper.overview(json);
  }

  Future<AuthTokens> _requireTokens() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens;
  }
}
