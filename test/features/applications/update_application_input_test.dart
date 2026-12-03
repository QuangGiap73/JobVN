import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/applications/domain/application_detail_repository.dart';

void main() {
  test('maps the complete editable snapshot and content version', () {
    const input = UpdateApplicationInput(
      fullName: '  Nguyễn Văn A  ',
      phone: ' 0912345678 ',
      contactEmail: ' a@example.com ',
      skills: ['Giao tiếp'],
      experiences: [
        {'position': 'Phục vụ'},
      ],
      educations: [
        {'school': 'Đại học A'},
      ],
      availability: [
        {
          'day': 'MON',
          'slots': ['MORNING'],
        },
      ],
      intro: '  Xin chào  ',
      consent: true,
      contentVersion: 3,
    );

    expect(input.toJson(), {
      'fullName': 'Nguyễn Văn A',
      'phone': '0912345678',
      'contactEmail': 'a@example.com',
      'skills': ['Giao tiếp'],
      'experiences': [
        {'position': 'Phục vụ'},
      ],
      'educations': [
        {'school': 'Đại học A'},
      ],
      'availability': [
        {
          'day': 'MON',
          'slots': ['MORNING'],
        },
      ],
      'intro': 'Xin chào',
      'consent': true,
      'contentVersion': 3,
    });
  });

  test(
    'omits cvId to preserve the current CV when no replacement is chosen',
    () {
      const input = UpdateApplicationInput(
        fullName: 'Nguyễn Văn A',
        phone: '0912345678',
        contactEmail: 'a@example.com',
        skills: [],
        experiences: [],
        educations: [],
        availability: [],
        consent: true,
        contentVersion: 1,
      );

      expect(input.toJson().containsKey('cvId'), isFalse);
    },
  );
}
