class SeekerProfileOverview {
  const SeekerProfileOverview({
    required this.fullName,
    this.avatarUrl,
    this.area,
    this.phone,
    this.contactEmail,
    this.zalo,
  });

  final String fullName;
  final String? avatarUrl;
  final String? area;
  final String? phone;
  final String? contactEmail;
  final String? zalo;
}

class ContactInformationUpdate {
  const ContactInformationUpdate({
    required this.phone,
    required this.contactEmail,
    required this.zalo,
  });

  final String? phone;
  final String? contactEmail;
  final String? zalo;

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'contactEmail': contactEmail,
    'zalo': zalo,
  };
}
