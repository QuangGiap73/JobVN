class ApplicationJobSummary {
  const ApplicationJobSummary({
    required this.id,
    required this.title,
    this.employerName,
    this.employerLogoUrl,
  });
  final String id;
  final String title;
  final String? employerName;
  final String? employerLogoUrl;
}

class ApplicationPrefill {
  const ApplicationPrefill({
    required this.fullName,
    required this.skills,
    required this.experiences,
    required this.educations,
    required this.availability,
    this.phone,
    this.contactEmail,
  });
  final String fullName;
  final String? phone;
  final String? contactEmail;
  final List<String> skills;
  final List<Map<String, dynamic>> experiences;
  final List<Map<String, dynamic>> educations;
  final List<Map<String, dynamic>> availability;
}

class ApplicationFormData {
  const ApplicationFormData({
    required this.job,
    required this.jobRevisionId,
    required this.canApply,
    required this.prefill,
    required this.maxIntroLength,
    this.blocker,
    this.previousApplicationId,
  });
  final ApplicationJobSummary job;
  final String jobRevisionId;
  final bool canApply;
  final String? blocker;
  final String? previousApplicationId;
  final ApplicationPrefill prefill;
  final int maxIntroLength;
}

class SubmitApplicationInput {
  const SubmitApplicationInput({
    required this.fullName,
    required this.phone,
    required this.contactEmail,
    required this.skills,
    required this.experiences,
    required this.educations,
    required this.availability,
    required this.consent,
    required this.jobId,
    required this.jobRevisionId,
    required this.submissionKey,
    this.intro,
    this.cvId,
    this.previousApplicationId,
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
  final String jobId;
  final String jobRevisionId;
  final String submissionKey;
  final String? previousApplicationId;

  Map<String, dynamic> toJson() {
    final trimmedIntro = intro?.trim();
    return {
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'contactEmail': contactEmail.trim(),
      'skills': skills,
      'experiences': experiences,
      'educations': educations,
      'availability': availability,
      if (trimmedIntro != null && trimmedIntro.isNotEmpty)
        'intro': trimmedIntro,
      if (cvId != null && cvId!.isNotEmpty) 'cvId': cvId,
      'consent': consent,
      'jobId': jobId,
      'jobRevisionId': jobRevisionId,
      'submissionKey': submissionKey,
      if (previousApplicationId != null && previousApplicationId!.isNotEmpty)
        'previousApplicationId': previousApplicationId,
    };
  }
}
