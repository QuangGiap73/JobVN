import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/core/error/app_exception.dart';
import 'package:job_vn/features/applications/data/application_mapper.dart';
import 'package:job_vn/features/applications/domain/application_form.dart';
import 'package:job_vn/features/applications/domain/application_repository.dart';
import 'package:job_vn/features/applications/presentation/providers/application_provider.dart';
import 'package:job_vn/features/applications/presentation/providers/apply_job_provider.dart';
import 'package:job_vn/features/applications/presentation/state/apply_job_state.dart';
import 'package:job_vn/features/applications/presentation/widgets/application_success_dialog.dart';
import 'package:job_vn/features/profiles/domain/cv.dart';
import 'package:job_vn/features/profiles/domain/cv_repository.dart';
import 'package:job_vn/features/profiles/presentation/providers/cv_provider.dart';

void main() {
  group('ApplicationMapper & SubmitApplicationInput', () {
    test('maps application form response and normalizes blank strings', () {
      final form = ApplicationMapper.form({
        'job': {
          'id': 'job-1',
          'title': 'Nhân viên pha chế',
          'employerName': 'Costa Coffee',
          'employerLogoUrl': '  ',
        },
        'jobRevisionId': 'rev-1',
        'canApply': true,
        'blocker': '',
        'latestApplication': {'id': 'app-0'},
        'prefill': {
          'fullName': 'Nguyễn Văn A',
          'phone': '0912345678',
          'contactEmail': 'a@gmail.com',
          'skills': ['Pha chế', 'Giao tiếp'],
          'experiences': [
            {'title': 'Barista'},
          ],
          'educations': [],
          'availability': [
            {'day': 'MON'},
          ],
        },
        'limits': {'maxIntroLength': 500},
      });

      expect(form.job.id, 'job-1');
      expect(form.job.title, 'Nhân viên pha chế');
      expect(form.job.employerName, 'Costa Coffee');
      expect(form.job.employerLogoUrl, isNull);
      expect(form.jobRevisionId, 'rev-1');
      expect(form.canApply, isTrue);
      expect(form.blocker, isNull);
      expect(form.previousApplicationId, 'app-0');
      expect(form.prefill.skills, ['Pha chế', 'Giao tiếp']);
      expect(form.prefill.experiences, hasLength(1));
      expect(form.prefill.availability, hasLength(1));
      expect(form.maxIntroLength, 500);
    });

    test('SubmitApplicationInput.toJson omits null/blank optional fields', () {
      const input = SubmitApplicationInput(
        fullName: ' Nguyễn Văn A ',
        phone: ' 0912345678 ',
        contactEmail: ' a@gmail.com ',
        skills: ['Pha chế'],
        experiences: [],
        educations: [],
        availability: [],
        intro: '   ',
        cvId: null,
        consent: true,
        jobId: 'job-1',
        jobRevisionId: 'rev-1',
        submissionKey: 'key-1',
        previousApplicationId: null,
      );

      final json = input.toJson();
      expect(json['fullName'], 'Nguyễn Văn A');
      expect(json['phone'], '0912345678');
      expect(json['contactEmail'], 'a@gmail.com');
      expect(json.containsKey('intro'), isFalse);
      expect(json.containsKey('cvId'), isFalse);
      expect(json.containsKey('previousApplicationId'), isFalse);
      expect(json['consent'], isTrue);
      expect(json['submissionKey'], 'key-1');
    });
  });

  group('ApplyJobController', () {
    const sampleForm = ApplicationFormData(
      job: ApplicationJobSummary(
        id: 'job-1',
        title: 'Nhân viên pha chế',
        employerName: 'Costa Coffee',
      ),
      jobRevisionId: 'rev-1',
      canApply: true,
      previousApplicationId: 'app-prev',
      prefill: ApplicationPrefill(
        fullName: 'Nguyễn Văn A',
        phone: '0912345678',
        contactEmail: 'a@gmail.com',
        skills: ['Pha chế'],
        experiences: [
          {'company': 'Cafe X'},
        ],
        educations: [
          {'school': 'College Y'},
        ],
        availability: [
          {'shift': 'MORNING'},
        ],
      ),
      maxIntroLength: 300,
    );

    test('validates required fields and consent before submitting', () async {
      final appRepo = _FakeApplicationRepository();
      final cvRepo = _FakeCvRepository();
      final container = ProviderContainer(
        overrides: [
          applicationRepositoryProvider.overrideWithValue(appRepo),
          cvRepositoryProvider.overrideWithValue(cvRepo),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(
        applyJobControllerProvider('job-1').notifier,
      );
      final ok = await controller.submit(
        form: sampleForm,
        fullName: '',
        phone: '123',
        contactEmail: 'invalid-email',
        intro: '',
      );

      expect(ok, isFalse);
      final state = container.read(applyJobControllerProvider('job-1'));
      expect(state.status, ApplyJobStatus.failure);
      expect(state.fullNameError, isNotNull);
      expect(state.phoneError, isNotNull);
      expect(state.emailError, isNotNull);
      expect(state.consentError, isNotNull);
      expect(appRepo.submittedInputs, isEmpty);
    });

    test('uploads picked CV once and reuses submissionKey on retry', () async {
      final appRepo = _FakeApplicationRepository(failFirstSubmit: true);
      final cvRepo = _FakeCvRepository();
      final container = ProviderContainer(
        overrides: [
          applicationRepositoryProvider.overrideWithValue(appRepo),
          cvRepositoryProvider.overrideWithValue(cvRepo),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(
        applyJobControllerProvider('job-1').notifier,
      );
      controller.setPickedFile(
        name: 'my_cv.pdf',
        contentType: 'application/pdf',
        sizeBytes: 1024,
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      controller.setConsent(true);

      final firstTry = await controller.submit(
        form: sampleForm,
        fullName: 'Nguyễn Văn A',
        phone: '0912345678',
        contactEmail: 'a@gmail.com',
        intro: 'Tôi muốn ứng tuyển vị trí này.',
      );
      expect(firstTry, isFalse);
      expect(cvRepo.uploadCount, 1);

      final secondTry = await controller.submit(
        form: sampleForm,
        fullName: 'Nguyễn Văn A',
        phone: '0912345678',
        contactEmail: 'a@gmail.com',
        intro: 'Tôi muốn ứng tuyển vị trí này.',
      );
      expect(secondTry, isTrue);
      // Should reuse uploadedCvId without uploading again
      expect(cvRepo.uploadCount, 1);
      expect(appRepo.submittedInputs, hasLength(2));
      expect(
        appRepo.submittedInputs[0].submissionKey,
        appRepo.submittedInputs[1].submissionKey,
      );
      expect(appRepo.submittedInputs[1].cvId, 'cv-uploaded-1');
      expect(appRepo.submittedInputs[1].previousApplicationId, 'app-prev');
      expect(appRepo.submittedInputs[1].skills, ['Pha chế']);
    });
  });

  testWidgets('ApplicationSuccessDialog shows job title and triggers actions', (
    tester,
  ) async {
    var viewed = false;
    var continued = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ApplicationSuccessDialog(
            jobTitle: 'Nhân viên pha chế',
            onViewApplication: () => viewed = true,
            onContinueSearching: () => continued = true,
          ),
        ),
      ),
    );

    expect(find.text('Ứng tuyển thành công!'), findsOneWidget);
    expect(find.textContaining('Nhân viên pha chế.'), findsOneWidget);
    await tester.tap(find.text('Xem đơn ứng tuyển'));
    expect(viewed, isTrue);
    await tester.tap(find.text('Tiếp tục tìm việc'));
    expect(continued, isTrue);
  });
}

class _FakeApplicationRepository implements ApplicationRepository {
  _FakeApplicationRepository({this.failFirstSubmit = false});
  bool failFirstSubmit;
  final List<SubmitApplicationInput> submittedInputs = [];

  @override
  Future<ApplicationFormData> getForm(String jobId) =>
      throw UnimplementedError();

  @override
  Future<String> submit(SubmitApplicationInput input) async {
    submittedInputs.add(input);
    if (failFirstSubmit) {
      failFirstSubmit = false;
      throw const AppException(message: 'Lỗi mạng tạm thời');
    }
    return 'app-created-1';
  }
}

class _FakeCvRepository implements CvRepository {
  int uploadCount = 0;

  @override
  Future<CvItem> upload({
    required String name,
    required String contentType,
    required Uint8List bytes,
    required void Function(double progress) onProgress,
  }) async {
    uploadCount++;
    onProgress(1);
    return CvItem(
      id: 'cv-uploaded-$uploadCount',
      name: name,
      contentType: contentType,
      sizeBytes: bytes.length,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<void> delete(String id) => throw UnimplementedError();

  @override
  Future<Uri> downloadUri(String id) => throw UnimplementedError();

  @override
  Future<CvPage> list() async =>
      const CvPage(items: [], total: 0, page: 1, totalPages: 1);

  @override
  Future<CvItem> rename(String id, String name) => throw UnimplementedError();
}
