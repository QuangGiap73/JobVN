import 'seeker_profile.dart';

abstract interface class SeekerProfileRepository {
  Future<SeekerProfileOverview> getOverview();
  Future<SeekerProfileOverview> updateContactInformation(
    ContactInformationUpdate update,
  );
}
