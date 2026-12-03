import 'application_detail.dart';

abstract interface class ApplicationDetailRepository {
  Future<ApplicationDetail> getDetail(String applicationId);
  Future<ApplicationDetail> update(
    String applicationId,
    UpdateApplicationInput input,
  );
}

class UpdateApplicationInput {
  const UpdateApplicationInput({
    required this.fullName,
    required this.phone,
    required this.contactEmail,
    required this.skills,
    required this.experiences,
    required this.educations,
    required this.availability,
    required this.consent,
    required this.contentVersion,
    this.intro,
    this.cvId,
  });

  final String fullName;
  final String phone;
  final String contactEmail;
  final List<String> skills;
  final List<Map<String, dynamic>> experiences;
  final List<Map<String, dynamic>> educations;
  final List<Map<String, dynamic>> availability;
  final String? intro;
  final String? cvId;
  final bool consent;
  final int contentVersion;

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'phone': phone.trim(),
    'contactEmail': contactEmail.trim(),
    'skills': skills,
    'experiences': experiences,
    'educations': educations,
    'availability': availability,
    'intro': intro?.trim().isEmpty == true ? null : intro?.trim(),
    if (cvId != null) 'cvId': cvId,
    'consent': consent,
    'contentVersion': contentVersion,
  };
}
