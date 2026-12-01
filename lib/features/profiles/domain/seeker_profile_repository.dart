import 'seeker_profile.dart';

abstract interface class SeekerProfileRepository {
  Future<SeekerProfileOverview> getOverview();
  Future<SeekerProfileOverview> updateBasicProfile(BasicProfileUpdate update);
  Future<SeekerProfileOverview> updateContactInformation(
    ContactInformationUpdate update,
  );
  Future<SeekerProfileOverview> updateSkills(SkillsUpdate update);
  Future<WorkExperience> addExperience(SaveExperienceInput input);
  Future<WorkExperience> updateExperience(String id, SaveExperienceInput input);
  Future<void> deleteExperience(String id);
  Future<Education> addEducation(SaveEducationInput input);
  Future<Education> updateEducation(String id, SaveEducationInput input);
  Future<void> deleteEducation(String id);
  Future<SeekerProfileOverview> updateAvailability(AvailabilityUpdate update);
}
