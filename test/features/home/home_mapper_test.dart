import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/home/data/home_mapper.dart';
import 'package:job_vn/features/home/domain/home_models.dart';

void main() {
  test('maps home groups and job cards from API response', () {
    final result = HomeMapper.homeJobs({
      'groups': [
        {
          'key': 'FEATURED',
          'total': 12,
          'items': [
            {
              'id': 'job-1',
              'title': 'Nhân viên pha chế',
              'categoryName': 'Pha chế',
              'employer': {
                'id': 'employer-1',
                'displayName': 'Costa Coffee',
                'logoUrl': 'https://example.com/logo.png',
              },
              'provinceName': 'Hà Nội',
              'wardName': 'Cầu Giấy',
              'workTypes': ['PART_TIME'],
              'termType': 'SHORT_TERM',
              'urgent': true,
              'wageMin': 300000,
              'wageMax': 350000.5,
              'wageAmount': null,
              'wageUnit': 'DAY',
              'scheduleMode': 'FLEXIBLE_RECURRING',
              'scheduleText': 'Ca sáng',
              'startAt': '2026-12-01T01:00:00.000Z',
              'coverImageUrl': null,
              'publishedAt': '2026-11-30T08:00:00.000Z',
              'effectiveEndAt': '2026-12-15T08:00:00.000Z',
              'expiringSoon': false,
              'locationPrecision': 'APPROXIMATE',
              'distanceKm': 4.3,
              'sponsored': true,
              'saved': false,
            },
          ],
        },
      ],
    });

    expect(result.groups, hasLength(1));
    final group = result.groups.single;
    expect(group.key, HomeGroupKey.featured);
    expect(group.total, 12);
    final job = group.items.single;
    expect(job.id, 'job-1');
    expect(job.employer.displayName, 'Costa Coffee');
    expect(job.workTypes, [JobWorkType.partTime]);
    expect(job.wageMax, 350000.5);
    expect(job.wageUnit, WageUnit.day);
    expect(job.distanceKm, 4.3);
    expect(job.locationPrecision, LocationPrecision.approximate);
    expect(job.saved, isFalse);
  });

  test('maps nullable values and future enum values safely', () {
    final job = HomeMapper.jobCard({
      'id': 'job-2',
      'title': 'Công việc mới',
      'employer': {'id': 'employer-2'},
      'workTypes': ['FUTURE_TYPE'],
      'urgent': false,
      'publishedAt': 'invalid-date',
      'expiringSoon': false,
      'sponsored': false,
      'saved': null,
    });

    expect(job.workTypes, [JobWorkType.unknown]);
    expect(job.termType, isNull);
    expect(job.saved, isNull);
    expect(
      job.publishedAt,
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  });
}
