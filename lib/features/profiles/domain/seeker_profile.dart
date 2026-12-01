class SeekerProfileOverview {
  const SeekerProfileOverview({
    required this.fullName,
    this.avatarUrl,
    this.area,
    this.address,
    this.profileLink,
    this.phone,
    this.contactEmail,
    this.zalo,
    this.skills = const [],
    this.experiences = const [],
    this.educations = const [],
    this.availability = const [],
  });

  final String fullName;
  final String? avatarUrl;
  final String? area;
  final String? address;
  final String? profileLink;
  final String? phone;
  final String? contactEmail;
  final String? zalo;
  final List<String> skills;
  final List<WorkExperience> experiences;
  final List<Education> educations;
  final List<AvailabilityDay> availability;

  SeekerProfileOverview copyWith({
    String? fullName,
    String? avatarUrl,
    String? area,
    String? address,
    String? profileLink,
    String? phone,
    String? contactEmail,
    String? zalo,
    List<String>? skills,
    List<WorkExperience>? experiences,
    List<Education>? educations,
    List<AvailabilityDay>? availability,
  }) => SeekerProfileOverview(
    fullName: fullName ?? this.fullName,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    area: area ?? this.area,
    address: address ?? this.address,
    profileLink: profileLink ?? this.profileLink,
    phone: phone ?? this.phone,
    contactEmail: contactEmail ?? this.contactEmail,
    zalo: zalo ?? this.zalo,
    skills: skills ?? this.skills,
    experiences: experiences ?? this.experiences,
    educations: educations ?? this.educations,
    availability: availability ?? this.availability,
  );
}

class BasicProfileUpdate {
  const BasicProfileUpdate({
    required this.fullName,
    required this.area,
    required this.address,
    required this.profileLink,
  });

  final String fullName;
  final String? area;
  final String? address;
  final String? profileLink;

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'area': area,
    'address': address,
    'profileLink': profileLink,
  };
}

enum WeekDay {
  monday('MON', 'T2'),
  tuesday('TUE', 'T3'),
  wednesday('WED', 'T4'),
  thursday('THU', 'T5'),
  friday('FRI', 'T6'),
  saturday('SAT', 'T7'),
  sunday('SUN', 'CN');

  const WeekDay(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static WeekDay? fromApi(Object? value) {
    for (final day in values) {
      if (day.apiValue == value?.toString()) return day;
    }
    return null;
  }
}

enum AvailabilitySlot {
  morning('MORNING', 'Sáng'),
  afternoon('AFTERNOON', 'Chiều'),
  evening('EVENING', 'Tối');

  const AvailabilitySlot(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static AvailabilitySlot? fromApi(Object? value) {
    for (final slot in values) {
      if (slot.apiValue == value?.toString()) return slot;
    }
    return null;
  }
}

class AvailabilityDay {
  const AvailabilityDay({required this.day, required this.slots});

  final WeekDay day;
  final Set<AvailabilitySlot> slots;

  Map<String, dynamic> toJson() => {
    'day': day.apiValue,
    'slots': slots.map((slot) => slot.apiValue).toList(),
  };
}

class AvailabilityUpdate {
  const AvailabilityUpdate(this.days);
  final List<AvailabilityDay> days;

  Map<String, dynamic> toJson() => {
    'availability': days.map((day) => day.toJson()).toList(),
  };
}

enum EducationStatus {
  studying('STUDYING', 'Đang học'),
  graduated('GRADUATED', 'Đã tốt nghiệp'),
  paused('PAUSED', 'Tạm dừng'),
  dropped('DROPPED', 'Đã thôi học');

  const EducationStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static EducationStatus? fromApi(Object? value) {
    for (final status in values) {
      if (status.apiValue == value?.toString()) return status;
    }
    return null;
  }
}

class Education {
  const Education({
    required this.id,
    required this.school,
    this.major,
    this.status,
    this.startYear,
    this.endYear,
  });

  final String id;
  final String school;
  final String? major;
  final EducationStatus? status;
  final int? startYear;
  final int? endYear;
}

class SaveEducationInput {
  const SaveEducationInput({
    required this.school,
    this.major,
    this.status,
    this.startYear,
    this.endYear,
  });

  final String school;
  final String? major;
  final EducationStatus? status;
  final int? startYear;
  final int? endYear;

  Map<String, dynamic> toJson() => {
    'school': school,
    'major': major,
    'status': status?.apiValue,
    'startYear': startYear,
    'endYear': endYear,
  };
}

class WorkExperience {
  const WorkExperience({
    required this.id,
    required this.position,
    required this.isCurrent,
    this.workplace,
    this.startMonth,
    this.endMonth,
    this.description,
  });

  final String id;
  final String position;
  final String? workplace;
  final String? startMonth;
  final String? endMonth;
  final bool isCurrent;
  final String? description;
}

class SaveExperienceInput {
  const SaveExperienceInput({
    required this.position,
    required this.isCurrent,
    this.workplace,
    this.startMonth,
    this.endMonth,
    this.description,
  });

  final String position;
  final String? workplace;
  final String? startMonth;
  final String? endMonth;
  final bool isCurrent;
  final String? description;

  Map<String, dynamic> toJson() => {
    'position': position,
    'workplace': workplace,
    'startMonth': startMonth,
    'endMonth': isCurrent ? null : endMonth,
    'isCurrent': isCurrent,
    'description': description,
  };
}

class SkillsUpdate {
  const SkillsUpdate(this.skills);

  final List<String> skills;

  Map<String, dynamic> toJson() => {'skills': skills};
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
