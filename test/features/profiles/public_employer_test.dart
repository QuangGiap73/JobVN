import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/home/domain/home_models.dart';
import 'package:job_vn/features/profiles/data/public_employer_mapper.dart';
import 'package:job_vn/features/profiles/domain/public_employer.dart';
import 'package:job_vn/features/profiles/domain/public_employer_repository.dart';
import 'package:job_vn/features/profiles/presentation/providers/public_employer_provider.dart';
import 'package:job_vn/features/profiles/presentation/state/public_employer_state.dart';
import 'package:job_vn/features/profiles/presentation/widgets/public_employer_widgets.dart';

void main() {
  group('PublicEmployerMapper', () {
    test('maps PublicEmployerDto with null profileViewRate', () {
      final employer = PublicEmployerMapper.employer({
        'id': 'emp-1',
        'displayName': 'Costa Coffee',
        'employerType': 'COMPANY',
        'logoUrl': '  ',
        'area': 'Quận Cầu Giấy, Hà Nội',
        'bio': 'Chuỗi cà phê',
        'industry': 'F&B',
        'companySize': '50-100 người',
        'website': 'https://costa.vn',
        'joinedAt': '2026-11-20T08:00:00.000Z',
        'emailVerified': true,
        'approvedJobCount': 4,
        'profileViewRate': null,
      });

      expect(employer.id, 'emp-1');
      expect(employer.displayName, 'Costa Coffee');
      expect(employer.employerType, EmployerKind.company);
      expect(employer.logoUrl, isNull);
      expect(employer.emailVerified, isTrue);
      expect(employer.approvedJobCount, 4);
      expect(employer.profileViewRate, isNull);
    });
  });

  group('PublicEmployerController', () {
    test('loads employer, jobs, follow status and toggles follow/notify', () async {
      final repo = _FakePublicEmployerRepository();
      final container = ProviderContainer(
        overrides: [
          publicEmployerRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(
        publicEmployerControllerProvider('emp-1'),
        (_, _) {},
      );
      addTearDown(sub.close);

      final controller = container.read(
        publicEmployerControllerProvider('emp-1').notifier,
      );
      await controller.load();

      final loaded = container.read(publicEmployerControllerProvider('emp-1'));
      expect(loaded.status, PublicEmployerStatus.ready);
      expect(loaded.employer?.displayName, 'Costa Coffee');
      expect(loaded.jobs, hasLength(1));
      expect(loaded.isFollowing, isFalse);

      await controller.toggleFollow();
      var current = container.read(publicEmployerControllerProvider('emp-1'));
      expect(current.isFollowing, isTrue);
      expect(current.notifyNewJobs, isTrue);

      await controller.toggleNotifyNewJobs();
      current = container.read(publicEmployerControllerProvider('emp-1'));
      expect(current.isFollowing, isTrue);
      expect(current.notifyNewJobs, isFalse);

      await controller.toggleFollow();
      current = container.read(publicEmployerControllerProvider('emp-1'));
      expect(current.isFollowing, isFalse);
      expect(current.notifyNewJobs, isFalse);
    });
  });

  testWidgets('EmployerMetricsCard renders fallback for null profileViewRate', (
    tester,
  ) async {
    final employer = PublicEmployer(
      id: 'emp-1',
      displayName: 'Costa Coffee',
      joinedAt: DateTime(2026, 11, 20),
      emailVerified: true,
      approvedJobCount: 7,
      profileViewRate: null,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EmployerMetricsCard(employer: employer)),
      ),
    );

    expect(find.text('7'), findsOneWidget);
    expect(find.text('Chưa đủ dữ liệu'), findsOneWidget);
    expect(find.text('20/11/2026'), findsOneWidget);
  });
}

class _FakePublicEmployerRepository implements PublicEmployerRepository {
  bool _following = false;
  bool _notify = false;

  @override
  Future<PublicEmployer> getEmployer(String employerId) async => PublicEmployer(
    id: employerId,
    displayName: 'Costa Coffee',
    employerType: EmployerKind.company,
    joinedAt: DateTime(2026, 11, 20),
    emailVerified: true,
    approvedJobCount: 3,
    profileViewRate: 85,
  );

  @override
  Future<EmployerJobsPage> getEmployerJobs(
    String employerId, {
    int page = 1,
    int limit = 20,
  }) async => EmployerJobsPage(
    items: [
      JobCard(
        id: 'job-1',
        title: 'Nhân viên pha chế',
        employer: JobCardEmployer(id: employerId, displayName: 'Costa Coffee'),
        workTypes: const [JobWorkType.partTime],
        urgent: false,
        publishedAt: DateTime(2026, 11, 25),
        expiringSoon: false,
        sponsored: false,
      ),
    ],
    total: 1,
    page: page,
    limit: limit,
    totalPages: 1,
  );

  @override
  Future<EmployerFollowStatus?> getFollowStatus(String employerId) async =>
      EmployerFollowStatus(following: _following, notifyNewJobs: _notify);

  @override
  Future<EmployerFollowStatus> setFollow(
    String employerId, {
    required bool notifyNewJobs,
  }) async {
    _following = true;
    _notify = notifyNewJobs;
    return EmployerFollowStatus(following: _following, notifyNewJobs: _notify);
  }

  @override
  Future<void> unfollow(String employerId) async {
    _following = false;
    _notify = false;
  }
}
