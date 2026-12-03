import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../../profiles/presentation/providers/cv_provider.dart';
import '../../domain/application_form.dart';
import '../providers/application_provider.dart';
import '../providers/apply_job_provider.dart';
import '../state/apply_job_state.dart';
import '../widgets/application_success_dialog.dart';
import '../widgets/apply_job_widgets.dart';

class ApplyJobPage extends ConsumerStatefulWidget {
  const ApplyJobPage({super.key, required this.jobId});
  final String jobId;

  @override
  ConsumerState<ApplyJobPage> createState() => _ApplyJobPageState();
}

class _ApplyJobPageState extends ConsumerState<ApplyJobPage> {
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _introController = TextEditingController();
  bool _prefilled = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _introController.dispose();
    super.dispose();
  }

  void _applyPrefill(ApplicationFormData form) {
    if (_prefilled) return;
    _prefilled = true;
    _fullNameController.text = form.prefill.fullName;
    _phoneController.text = form.prefill.phone ?? '';
    _emailController.text = form.prefill.contactEmail ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(applicationFormProvider(widget.jobId));
    final applyState = ref.watch(applyJobControllerProvider(widget.jobId));
    final savedCvs = ref.watch(cvControllerProvider.select((s) => s.items));

    ref.listen<AsyncValue<ApplicationFormData>>(
      applicationFormProvider(widget.jobId),
      (_, next) {
        final data = next.value;
        if (data != null) _applyPrefill(data);
      },
    );

    ref.listen<ApplyJobState>(applyJobControllerProvider(widget.jobId), (
      previous,
      next,
    ) {
      if (next.status == ApplyJobStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage &&
          next.fullNameError == null &&
          next.phoneError == null &&
          next.emailError == null &&
          next.introError == null &&
          next.consentError == null) {
        _showMessage(next.errorMessage!);
      }
    });

    final formData = formAsync.value;
    if (formData != null) _applyPrefill(formData);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: AppTabBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _ApplyHeader(),
              Expanded(
                child: formAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: applyPurple),
                  ),
                  error: (_, _) => _ApplyLoadError(
                    onRetry: () =>
                        ref.invalidate(applicationFormProvider(widget.jobId)),
                  ),
                  data: (form) {
                    if (!form.canApply) {
                      return _ApplyBlockedView(
                        blocker: form.blocker,
                        onBack: () => context.pop(),
                      );
                    }
                    final controller = ref.read(
                      applyJobControllerProvider(widget.jobId).notifier,
                    );
                    return RepaintBoundary(
                      child: CustomScrollView(
                        cacheExtent: 800,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 156),
                            sliver: SliverList.list(
                              children: [
                                RepaintBoundary(
                                  child: ApplyJobSummaryCard(job: form.job),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'Thông tin liên hệ',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: applyText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ApplyLabeledTextField(
                                  label: 'Họ và tên',
                                  requiredField: true,
                                  controller: _fullNameController,
                                  hintText: 'Nhập họ và tên',
                                  textCapitalization: TextCapitalization.words,
                                  errorText: applyState.fullNameError,
                                  onChanged: (_) => controller.clearFieldError(
                                    fullName: true,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ApplyLabeledTextField(
                                  label: 'Số điện thoại',
                                  requiredField: true,
                                  controller: _phoneController,
                                  hintText: 'Nhập số điện thoại',
                                  keyboardType: TextInputType.phone,
                                  errorText: applyState.phoneError,
                                  onChanged: (_) =>
                                      controller.clearFieldError(phone: true),
                                ),
                                const SizedBox(height: 12),
                                ApplyLabeledTextField(
                                  label: 'Email',
                                  requiredField: true,
                                  controller: _emailController,
                                  hintText: 'abc@gmail.com',
                                  keyboardType: TextInputType.emailAddress,
                                  errorText: applyState.emailError,
                                  onChanged: (_) =>
                                      controller.clearFieldError(email: true),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'Thư giới thiệu',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: applyText,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _introController,
                                  minLines: 4,
                                  maxLines: 6,
                                  maxLength: form.maxIntroLength,
                                  onChanged: (_) =>
                                      controller.clearFieldError(intro: true),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    height: 1.4,
                                    color: applyText,
                                  ),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Viết giới thiệu ngắn gọn về bản thân và nêu rõ mong muốn, lý do làm việc',
                                    hintMaxLines: 3,
                                    filled: true,
                                    fillColor: Colors.white.withValues(
                                      alpha: .88,
                                    ),
                                    constraints: const BoxConstraints(
                                      minHeight: 108,
                                    ),
                                    contentPadding: const EdgeInsets.all(14),
                                    counterStyle: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color: Color(0x801A1A1A),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: applyState.introError != null
                                            ? applyErrorRed
                                            : const Color(0x241A1A1A),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: applyState.introError != null
                                            ? applyErrorRed
                                            : applyPurple,
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                ),
                                if (applyState.introError != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    applyState.introError!,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color: applyErrorRed,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                const Text(
                                  'CV ứng tuyển',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: applyText,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ApplyCvCard(
                                  state: applyState,
                                  savedCvs: savedCvs,
                                  onModeChanged: (mode) {
                                    controller.setCvSourceMode(mode);
                                    if (mode == CvSourceMode.existingCv &&
                                        applyState.selectedExistingCvId ==
                                            null &&
                                        savedCvs.isNotEmpty) {
                                      controller.selectExistingCv(
                                        savedCvs.first.id,
                                      );
                                    }
                                  },
                                  onPickFile: _pickCvFile,
                                  onClearPickedFile: controller.clearPickedFile,
                                  onSelectExistingCv:
                                      controller.selectExistingCv,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: formData != null && formData.canApply
          ? ApplyBottomBar(
              consent: applyState.consent,
              consentError: applyState.consentError,
              isBusy: applyState.isBusy,
              statusLabel: applyState.status == ApplyJobStatus.uploadingCv
                  ? 'Đang tải CV lên...'
                  : 'Đang gửi hồ sơ...',
              onToggleConsent: ref
                  .read(applyJobControllerProvider(widget.jobId).notifier)
                  .setConsent,
              onShowAgreement: _showAgreementDialog,
              onSubmit: () => _submit(formData),
            )
          : null,
    );
  }

  Future<void> _pickCvFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
    );
    if (file == null || !mounted) return;
    final length = await file.length();
    if (length == null) {
      _showMessage('Không thể đọc dung lượng file đã chọn.');
      return;
    }
    if (length > 5 * 1024 * 1024) {
      _showMessage('CV không được vượt quá 5 MB.');
      return;
    }
    final extension = (file.extension ?? '').toLowerCase();
    final contentType = switch (extension) {
      'pdf' => 'application/pdf',
      'doc' => 'application/msword',
      'docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      _ => '',
    };
    if (contentType.isEmpty) {
      _showMessage('Chỉ hỗ trợ file PDF, DOC hoặc DOCX.');
      return;
    }
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    ref
        .read(applyJobControllerProvider(widget.jobId).notifier)
        .setPickedFile(
          name: file.name,
          contentType: contentType,
          sizeBytes: length,
          bytes: bytes,
        );
  }

  Future<void> _submit(ApplicationFormData form) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final submitted = await ref
        .read(applyJobControllerProvider(widget.jobId).notifier)
        .submit(
          form: form,
          fullName: _fullNameController.text,
          phone: _phoneController.text,
          contactEmail: _emailController.text,
          intro: _introController.text,
        );
    if (!mounted || !submitted) return;
    final action = await ApplicationSuccessDialog.show(
      context,
      jobTitle: form.job.title,
    );
    if (!mounted) return;
    if (action == ApplySuccessAction.continueSearching) {
      context.go('/home');
    } else {
      context.pop(action);
    }
  }

  Future<void> _showAgreementDialog() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Thỏa thuận sử dụng dữ liệu cá nhân'),
      content: const Text(
        'Khi nhấn Ứng tuyển, họ tên, thông tin liên hệ, thư giới thiệu, CV đính kèm và thông tin hồ sơ ứng viên của bạn sẽ được chia sẻ với nhà tuyển dụng để phục vụ quá trình xem xét và liên hệ tuyển dụng cho công việc này.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đã hiểu'),
        ),
      ],
    ),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ApplyHeader extends StatelessWidget {
  const _ApplyHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 14, 16, 12),
    child: Row(
      children: [
        SizedBox(
          width: 24,
          height: 34,
          child: InkWell(
            onTap: () => context.pop(),
            borderRadius: BorderRadius.circular(10),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Icon(Icons.chevron_left_rounded, size: 28),
            ),
          ),
        ),
        const SizedBox(width: 2),
        const Text(
          'Ứng tuyển',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: applyText,
          ),
        ),
      ],
    ),
  );
}

class _ApplyLoadError extends StatelessWidget {
  const _ApplyLoadError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Không thể tải biểu mẫu ứng tuyển.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}

class _ApplyBlockedView extends StatelessWidget {
  const _ApplyBlockedView({required this.blocker, required this.onBack});
  final String? blocker;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final message = switch (blocker) {
      'ALREADY_APPLIED' => 'Bạn đã ứng tuyển công việc này.',
      'ATTEMPTS_EXHAUSTED' => 'Bạn đã hết lượt ứng tuyển công việc này.',
      _ => 'Công việc hiện không còn nhận hồ sơ.',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: applyText,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onBack, child: const Text('Quay lại')),
          ],
        ),
      ),
    );
  }
}
