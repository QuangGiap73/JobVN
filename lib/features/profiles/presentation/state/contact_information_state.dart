enum ContactInformationStatus { idle, submitting, success, failure }

class ContactInformationState {
  const ContactInformationState({
    this.phone = '',
    this.zalo = '',
    this.contactEmail = '',
    this.sharePhone = true,
    this.shareZalo = true,
    this.shareEmail = false,
    this.status = ContactInformationStatus.idle,
    this.errorMessage,
  });

  final String phone;
  final String zalo;
  final String contactEmail;
  final bool sharePhone;
  final bool shareZalo;
  final bool shareEmail;
  final ContactInformationStatus status;
  final String? errorMessage;

  bool get isSubmitting => status == ContactInformationStatus.submitting;

  ContactInformationState copyWith({
    String? phone,
    String? zalo,
    String? contactEmail,
    bool? sharePhone,
    bool? shareZalo,
    bool? shareEmail,
    ContactInformationStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => ContactInformationState(
    phone: phone ?? this.phone,
    zalo: zalo ?? this.zalo,
    contactEmail: contactEmail ?? this.contactEmail,
    sharePhone: sharePhone ?? this.sharePhone,
    shareZalo: shareZalo ?? this.shareZalo,
    shareEmail: shareEmail ?? this.shareEmail,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
