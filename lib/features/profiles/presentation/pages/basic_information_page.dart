import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../providers/basic_information_provider.dart';
import '../state/basic_information_state.dart';

class BasicInformationPage extends ConsumerStatefulWidget {
  const BasicInformationPage({super.key});

  @override
  ConsumerState<BasicInformationPage> createState() =>
      _BasicInformationPageState();
}

class _BasicInformationPageState extends ConsumerState<BasicInformationPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _addressController;
  late final TextEditingController _linkController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(basicInformationControllerProvider);
    _nameController = TextEditingController(text: initial.fullName);
    _areaController = TextEditingController(text: initial.area);
    _addressController = TextEditingController(text: initial.address);
    _linkController = TextEditingController(text: initial.profileLink);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(basicInformationControllerProvider);
    final notifier = ref.read(basicInformationControllerProvider.notifier);
    ref.listen(basicInformationControllerProvider, (previous, next) {
      if (next.status == BasicInformationStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _message(next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(10, 24, 10, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _PageHeader(),
                      const SizedBox(height: 17),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 13),
                        decoration: BoxDecoration(
                          color: const Color(0x4DFFFFFF),
                          border: Border.all(color: const Color(0x1A1A1A1A)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            _LabeledField(
                              label: 'Họ và tên',
                              required: true,
                              hint: 'Nhập họ và tên',
                              controller: _nameController,
                              maxLength: 100,
                              onChanged: notifier.fullNameChanged,
                            ),
                            const SizedBox(height: 12),
                            _LabeledField(
                              label: 'Vị trí',
                              hint: 'Chọn vị trí làm việc',
                              controller: _areaController,
                              maxLength: 100,
                              onChanged: notifier.areaChanged,
                            ),
                            const SizedBox(height: 12),
                            const _UnsupportedBirthDateField(),
                            const SizedBox(height: 12),
                            _LabeledField(
                              label: 'Địa chỉ',
                              hint: 'Nhập địa chỉ',
                              controller: _addressController,
                              maxLength: 255,
                              onChanged: notifier.addressChanged,
                            ),
                            const SizedBox(height: 12),
                            _LabeledField(
                              label: 'Link ABC Profile',
                              required: true,
                              hint: 'https://www.abc.vn/alexjohnson-119382',
                              controller: _linkController,
                              keyboardType: TextInputType.url,
                              onChanged: notifier.profileLinkChanged,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: state.isSubmitting ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6155F5),
                      disabledBackgroundColor: const Color(0x996155F5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: state.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Lưu thay đổi',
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

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await ref
        .read(basicInformationControllerProvider.notifier)
        .submit();
    if (!mounted || !saved) return;
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Đã cập nhật thông tin cơ bản.')),
      );
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader();

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: context.pop,
    borderRadius: BorderRadius.circular(8),
    child: Transform.translate(
      offset: const Offset(-5, 0),
      child: const SizedBox(
        height: 29,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_left_rounded,
              size: 30,
              weight: 700,
              color: Color(0xFF1A1A1A),
            ),
            Text(
              'Cập nhật thông tin cơ bản',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                height: 1,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
    this.required = false,
    this.maxLength,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool required;
  final int? maxLength;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _FieldLabel(text: label, required: required),
      const SizedBox(height: 7),
      SizedBox(
        height: 45,
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          maxLength: maxLength,
          keyboardType: keyboardType,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w400,
            color: Color(0xFF1A1A1A),
          ),
          decoration: _decoration(hint),
        ),
      ),
    ],
  );
}

class _UnsupportedBirthDateField extends StatelessWidget {
  const _UnsupportedBirthDateField();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _FieldLabel(text: 'Ngày sinh', required: true),
      const SizedBox(height: 7),
      SizedBox(
        height: 45,
        child: TextField(
          readOnly: true,
          enabled: false,
          textAlignVertical: TextAlignVertical.center,
          decoration: _decoration('DD/MM/YYYY'),
        ),
      ),
    ],
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, required this.required});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: text,
      children: required
          ? const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Color(0xFFFF4848)),
              ),
            ]
          : null,
    ),
    style: const TextStyle(
      fontFamily: 'Inter',
      fontSize: 14,
      height: 1,
      fontWeight: FontWeight.w600,
      color: Color(0xFF1A1A1A),
    ),
  );
}

InputDecoration _decoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 1,
    fontWeight: FontWeight.w400,
    color: Color(0x801A1A1A),
  ),
  counterText: '',
  filled: true,
  fillColor: const Color(0xB3FFFFFF),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: Color(0x331A1A1A)),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: Color(0x331A1A1A)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: Color(0xFF6155F5)),
  ),
);
