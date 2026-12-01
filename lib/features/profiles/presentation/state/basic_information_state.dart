enum BasicInformationStatus { idle, submitting, success, failure }

class BasicInformationState {
  const BasicInformationState({
    this.fullName = '',
    this.area = '',
    this.address = '',
    this.profileLink = '',
    this.status = BasicInformationStatus.idle,
    this.errorMessage,
  });

  final String fullName;
  final String area;
  final String address;
  final String profileLink;
  final BasicInformationStatus status;
  final String? errorMessage;

  bool get isSubmitting => status == BasicInformationStatus.submitting;

  BasicInformationState copyWith({
    String? fullName,
    String? area,
    String? address,
    String? profileLink,
    BasicInformationStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => BasicInformationState(
    fullName: fullName ?? this.fullName,
    area: area ?? this.area,
    address: address ?? this.address,
    profileLink: profileLink ?? this.profileLink,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
