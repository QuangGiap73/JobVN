import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../providers/cv_provider.dart';
import '../state/cv_state.dart';
import '../widgets/cv_empty_state.dart';

class CvUploadPage extends ConsumerStatefulWidget {
  const CvUploadPage({super.key});

  @override
  ConsumerState<CvUploadPage> createState() => _CvUploadPageState();
}

class _CvUploadPageState extends ConsumerState<CvUploadPage> {
  PlatformFile? _file;
  bool _showRequiredError = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<CvState>(cvControllerProvider, (previous, next) {
      final message = next.errorMessage;
      if (next.status == CvStatus.failure &&
          message != null &&
          message != previous?.errorMessage) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _message(message);
        });
      }
    });
    final state = ref.watch(cvControllerProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(14, 24, 14, 15),
                        child: _UploadHeader(),
                      ),
                      const _UploadBanner(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(13, 14, 13, 0),
                        child: DashedUploadBox(
                          onTap: state.isBusy ? () {} : _pickFile,
                          hasError: _showRequiredError,
                          fileName: _file?.name,
                        ),
                      ),
                      if (_showRequiredError)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(14, 12, 14, 0),
                          child: Text(
                            'Vui lòng tải lên file',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: Color(0xFFFF4848),
                            ),
                          ),
                        ),
                      if (state.status == CvStatus.uploading)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LinearProgressIndicator(
                                value: state.uploadProgress,
                                color: const Color(0xFF6155F5),
                                backgroundColor: const Color(0x1A6155F5),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                'Đang tải lên ${(state.uploadProgress * 100).round()}%',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: Color(0x991A1A1A),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: state.isBusy ? null : _upload,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6155F5),
                      disabledBackgroundColor: const Color(0x996155F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: state.isBusy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Tải CV lên',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
    );
    if (file == null) return;
    final length = await file.length();
    if (length == null) {
      _message('Không thể đọc dung lượng file đã chọn.');
      return;
    }
    if (length > 5 * 1024 * 1024) {
      _message('CV không được vượt quá 5 MB.');
      return;
    }
    setState(() {
      _file = file;
      _showRequiredError = false;
    });
  }

  Future<void> _upload() async {
    final file = _file;
    if (file == null) {
      setState(() => _showRequiredError = true);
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
      _message('Chỉ hỗ trợ file PDF, DOC hoặc DOCX.');
      return;
    }
    final defaultName = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    final name = await _nameDialog(defaultName);
    if (name == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final uploaded = await ref
        .read(cvControllerProvider.notifier)
        .upload(name: name, contentType: contentType, bytes: bytes);
    if (!mounted || !uploaded) return;
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Đã tải CV lên.')));
  }

  Future<String?> _nameDialog(String initial) async {
    final controller = TextEditingController(text: initial);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tên CV'),
        content: TextField(
          controller: controller,
          maxLength: 100,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nhập tên CV'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(context, name);
            },
            child: const Text('Tải lên'),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _UploadHeader extends StatelessWidget {
  const _UploadHeader();

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: context.pop,
    child: Transform.translate(
      offset: const Offset(-5, 0),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.chevron_left_rounded, size: 30, weight: 700),
          Text(
            'Tải CV lên',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              height: 1,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    ),
  );
}

class _UploadBanner extends StatelessWidget {
  const _UploadBanner();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 110,
    padding: const EdgeInsets.fromLTRB(14, 18, 18, 14),
    color: const Color(0x1F6155F5),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload CV để có các cơ hội\nviệc làm tự tìm đến bạn',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              SizedBox(height: 9),
              Text(
                'Giảm đến 50% thời gian cần thiết để\ntìm được một công việc phù hợp.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  height: 1.25,
                  color: Color(0x801A1A1A),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Color(0xFF6155F5),
            borderRadius: BorderRadius.all(Radius.circular(22)),
          ),
          child: Icon(Icons.description_rounded, size: 56, color: Colors.white),
        ),
      ],
    ),
  );
}
