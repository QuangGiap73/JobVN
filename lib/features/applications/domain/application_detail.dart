import 'my_application.dart';

class ApplicationDetailJob {
  const ApplicationDetailJob({
    required this.id,
    required this.title,
    required this.status,
    this.employerName,
    this.employerLogoUrl,
    this.wardName,
    this.provinceName,
  });
  final String id;
  final String title;
  final String status;
  final String? employerName;
  final String? employerLogoUrl;
  final String? wardName;
  final String? provinceName;
}

class ApplicationSnapshot {
  const ApplicationSnapshot({
    required this.fullName,
    required this.phone,
    required this.contactEmail,
    required this.skills,
    required this.experiences,
    required this.educations,
    required this.availability,
    this.intro,
  });
  final String fullName;
  final String phone;
  final String contactEmail;
  final List<String> skills;
  final List<Map<String, dynamic>> experiences;
  final List<Map<String, dynamic>> educations;
  final List<Map<String, dynamic>> availability;
  final String? intro;
}

class ApplicationCv {
  const ApplicationCv({
    required this.name,
    required this.contentType,
    required this.sizeBytes,
  });
  final String name;
  final String contentType;
  final int sizeBytes;
}

class ApplicationDetail {
  const ApplicationDetail({
    required this.id,
    required this.jobId,
    required this.attemptNo,
    required this.contentVersion,
    required this.status,
    required this.submittedAt,
    required this.snapshot,
    required this.editable,
    required this.canReapply,
    required this.remainingAttempts,
    this.job,
    this.viewedAt,
    this.assessedAt,
    this.editedAt,
    this.cv,
  });
  final String id;
  final String jobId;
  final ApplicationDetailJob? job;
  final int attemptNo;
  final int contentVersion;
  final ApplicationStatus status;
  final DateTime submittedAt;
  final DateTime? viewedAt;
  final DateTime? assessedAt;
  final DateTime? editedAt;
  final ApplicationSnapshot snapshot;
  final ApplicationCv? cv;
  final bool editable;
  final bool canReapply;
  final int remainingAttempts;
}
