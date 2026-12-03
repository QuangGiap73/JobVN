import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../domain/application_detail.dart';
import '../../domain/application_form.dart';
import '../providers/application_detail_provider.dart';
import '../providers/edit_application_provider.dart';
import '../state/edit_application_state.dart';
import '../widgets/apply_job_widgets.dart';

class EditApplicationPage extends ConsumerStatefulWidget {
  const EditApplicationPage({super.key, required this.applicationId});
  final String applicationId;

  @override
  ConsumerState<EditApplicationPage> createState() =>
      _EditApplicationPageState();
}

class _EditApplicationPageState extends ConsumerState<EditApplicationPage> {
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _intro = TextEditingController();
  bool _initialized = false;
  String _initialName = '';
  String _initialPhone = '';
  String _initialEmail = '';
  String _initialIntro = '';

  @override
  void initState() {
    super.initState();
    for (final controller in [_fullName, _phone, _email, _intro]) {
      controller.addListener(_fieldChanged);
    }
  }

  @override
  void dispose() {
    for (final controller in [_fullName, _phone, _email, _intro]) {
      controller
        ..removeListener(_fieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  void _fieldChanged() {
    if (_initialized && mounted) setState(() {});
  }

  void _initialize(ApplicationDetail detail) {
    if (_initialized) return;
    _initialized = true;
    _initialName = detail.snapshot.fullName;
    _initialPhone = detail.snapshot.phone;
    _initialEmail = detail.snapshot.contactEmail;
    _initialIntro = detail.snapshot.intro ?? '';
    _fullName.text = _initialName;
    _phone.text = _initialPhone;
    _email.text = _initialEmail;
    _intro.text = _initialIntro;
  }

  bool get _fieldsChanged =>
      _fullName.text != _initialName ||
      _phone.text != _initialPhone ||
      _email.text != _initialEmail ||
      _intro.text != _initialIntro;

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(
      applicationDetailProvider(widget.applicationId),
    );
    final editState = ref.watch(
      editApplicationControllerProvider(widget.applicationId),
    );
    final detail = detailAsync.value;
    if (detail != null) _initialize(detail);

    ref.listen(editApplicationControllerProvider(widget.applicationId), (
      previous,
      next,
    ) {
      if (next.status == EditApplicationStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    final dirty = _initialized && (_fieldsChanged || !editState.consent);
    return PopScope(
      canPop: !dirty || editState.isSaving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || editState.isSaving) return;
        if (await _confirmDiscard() && context.mounted) context.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppTabBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _EditHeader(onBack: _back),
                Expanded(
                  child: detailAsync.when(
                    skipLoadingOnRefresh: false,
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: applyPurple),
                    ),
                    error: (error, _) => _LoadError(
                      message: error.toString(),
                      onRetry: () => ref.invalidate(
                        applicationDetailProvider(widget.applicationId),
                      ),
                    ),
                    data: (data) => data.editable
                        ? _form(data, editState)
                        : const _NoLongerEditable(),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: detail?.editable == true
            ? _SaveBar(saving: editState.isSaving, onSave: () => _save(detail!))
            : null,
      ),
    );
  }

  Widget _form(ApplicationDetail detail, EditApplicationState state) {
    final controller = ref.read(
      editApplicationControllerProvider(widget.applicationId).notifier,
    );
    final job = detail.job;
    return CustomScrollView(
      cacheExtent: 700,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 140),
          sliver: SliverList.list(
            children: [
              ApplyJobSummaryCard(
                job: ApplicationJobSummary(
                  id: detail.jobId,
                  title: job?.title ?? 'Công việc không còn khả dụng',
                  employerName: job?.employerName,
                  employerLogoUrl: job?.employerLogoUrl,
                ),
              ),
              const SizedBox(height: 18),
              const _SectionTitle('Thông tin liên hệ'),
              const SizedBox(height: 12),
              ApplyLabeledTextField(
                label: 'Họ và tên',
                requiredField: true,
                controller: _fullName,
                hintText: 'Nhập họ và tên',
                textCapitalization: TextCapitalization.words,
                errorText: state.fullNameError,
                onChanged: (_) => controller.clearErrors(),
              ),
              const SizedBox(height: 12),
              ApplyLabeledTextField(
                label: 'Số điện thoại',
                requiredField: true,
                controller: _phone,
                hintText: 'Nhập số điện thoại',
                keyboardType: TextInputType.phone,
                errorText: state.phoneError,
                onChanged: (_) => controller.clearErrors(),
              ),
              const SizedBox(height: 12),
              ApplyLabeledTextField(
                label: 'Email',
                requiredField: true,
                controller: _email,
                hintText: 'abc@gmail.com',
                keyboardType: TextInputType.emailAddress,
                errorText: state.emailError,
                onChanged: (_) => controller.clearErrors(),
              ),
              const SizedBox(height: 18),
              const _SectionTitle('Lời giới thiệu'),
              const SizedBox(height: 10),
              TextField(
                controller: _intro,
                minLines: 4,
                maxLines: 6,
                maxLength: 1000,
                onChanged: (_) => controller.clearErrors(),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1.4,
                  color: applyText,
                ),
                decoration: InputDecoration(
                  hintText: 'Viết giới thiệu ngắn gọn về bản thân',
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: .88),
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: _border(state.introError),
                  focusedBorder: _border(state.introError, focused: true),
                ),
              ),
              if (state.introError != null)
                Text(
                  state.introError!,
                  style: const TextStyle(color: applyErrorRed, fontSize: 12),
                ),
              const SizedBox(height: 18),
              _SharedDataCard(detail: detail),
              const SizedBox(height: 14),
              _ConsentTile(
                value: state.consent,
                error: state.consentError,
                onChanged: controller.setConsent,
              ),
            ],
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(String? error, {bool focused = false}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: error != null
              ? applyErrorRed
              : focused
              ? applyPurple
              : const Color(0x241A1A1A),
          width: focused ? 1.4 : 1,
        ),
      );

  Future<void> _save(ApplicationDetail detail) async {
    FocusScope.of(context).unfocus();
    final success = await ref
        .read(editApplicationControllerProvider(widget.applicationId).notifier)
        .save(
          detail: detail,
          fullName: _fullName.text,
          phone: _phone.text,
          contactEmail: _email.text,
          intro: _intro.text,
        );
    if (!mounted || !success) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Đã cập nhật đơn ứng tuyển.')),
      );
    context.pop(true);
  }

  Future<void> _back() async {
    final state = ref.read(
      editApplicationControllerProvider(widget.applicationId),
    );
    if (state.isSaving) return;
    if (!_fieldsChanged && state.consent) {
      context.pop();
      return;
    }
    if (await _confirmDiscard() && mounted) context.pop();
  }

  Future<bool> _confirmDiscard() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Bỏ thay đổi?'),
          content: const Text(
            'Những nội dung bạn vừa chỉnh sửa sẽ không được lưu.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Tiếp tục chỉnh sửa'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Bỏ thay đổi'),
            ),
          ],
        ),
      ) ??
      false;
}

class _EditHeader extends StatelessWidget {
  const _EditHeader({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 14, 16, 10),
    child: Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.chevron_left_rounded, size: 30),
        ),
        const Text(
          'Chỉnh sửa đơn ứng tuyển',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            height: 1,
            fontWeight: FontWeight.w700,
            color: applyText,
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Inter',
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: applyText,
    ),
  );
}

class _SharedDataCard extends StatelessWidget {
  const _SharedDataCard({required this.detail});
  final ApplicationDetail detail;
  @override
  Widget build(BuildContext context) {
    final snapshot = detail.snapshot;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x141A1A1A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Dữ liệu hồ sơ đã chia sẻ'),
          const SizedBox(height: 10),
          _SummaryLine('Kỹ năng', snapshot.skills.length),
          _SummaryLine('Kinh nghiệm', snapshot.experiences.length),
          _SummaryLine('Học vấn', snapshot.educations.length),
          _SummaryLine('Ngày có lịch rảnh', snapshot.availability.length),
          if (detail.cv != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'CV hiện tại: ${detail.cv!.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: Color(0xB31A1A1A),
                ),
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'Các nhóm trên được giữ nguyên trong lần chỉnh sửa này.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Color(0x996155F5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.label, this.count);
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text('$count mục'),
      ],
    ),
  );
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.value,
    required this.error,
    required this.onChanged,
  });
  final bool value;
  final String? error;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        onTap: () => onChanged(!value),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              activeColor: applyPurple,
              onChanged: (next) => onChanged(next ?? false),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'Tôi đồng ý chia sẻ nội dung đơn này với nhà tuyển dụng.',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
      if (error != null)
        Text(
          error!,
          style: const TextStyle(color: applyErrorRed, fontSize: 12),
        ),
    ],
  );
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.saving, required this.onSave});
  final bool saving;
  final VoidCallback onSave;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF9F9FC),
        border: Border(top: BorderSide(color: Color(0x141A1A1A))),
      ),
      child: FilledButton(
        onPressed: saving ? null : onSave,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: applyPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: saving
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text('Lưu thay đổi'),
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    ),
  );
}

class _NoLongerEditable extends StatelessWidget {
  const _NoLongerEditable();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'Đơn này không còn được chỉnh sửa vì nhà tuyển dụng đã xem hồ sơ.',
        textAlign: TextAlign.center,
      ),
    ),
  );
}
