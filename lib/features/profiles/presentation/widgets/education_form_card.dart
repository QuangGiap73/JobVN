import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../domain/seeker_profile.dart';

class EducationFormCard extends StatefulWidget {
  const EducationFormCard({
    required this.initial,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  final Education? initial;
  final bool isSaving;
  final Future<bool> Function(SaveEducationInput input) onSave;
  final VoidCallback? onCancel;

  @override
  State<EducationFormCard> createState() => _EducationFormCardState();
}

class _EducationFormCardState extends State<EducationFormCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _school;
  late final TextEditingController _major;
  EducationStatus? _status;
  int? _startYear;
  int? _endYear;

  @override
  void initState() {
    super.initState();
    _school = TextEditingController(text: widget.initial?.school);
    _major = TextEditingController(text: widget.initial?.major);
    _status = widget.initial?.status;
    _startYear = widget.initial?.startYear;
    _endYear = widget.initial?.endYear;
  }

  @override
  void dispose() {
    _school.dispose();
    _major.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .30),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x1A1A1A1A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.onCancel != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: widget.onCancel,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              const _Label(text: 'Trường học', required: true),
              const SizedBox(height: 8),
              _EducationTextField(
                controller: _school,
                hintText: 'Nhập tên trường',
                maxLength: 200,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Vui lòng nhập tên trường.'
                    : null,
              ),
              const SizedBox(height: 14),
              const _Label(text: 'Ngành học'),
              const SizedBox(height: 8),
              _EducationTextField(
                controller: _major,
                hintText: 'Nhập ngành học',
                maxLength: 200,
              ),
              const SizedBox(height: 14),
              const _Label(text: 'Tình trạng học tập'),
              const SizedBox(height: 8),
              DropdownButtonFormField<EducationStatus>(
                initialValue: _status,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                hint: const Text('Chọn tình trạng học tập'),
                style: _inputStyle,
                decoration: _decoration,
                items: [
                  for (final status in EducationStatus.values)
                    DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
              const SizedBox(height: 14),
              const _Label(text: 'Thời gian'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _YearField(
                      label: 'Năm bắt đầu',
                      value: _startYear,
                      onTap: () => _pickYear(true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _YearField(
                      label: _status == EducationStatus.studying
                          ? 'Năm dự kiến'
                          : 'Năm kết thúc',
                      value: _endYear,
                      onTap: () => _pickYear(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton(
            onPressed: widget.isSaving ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF6155F5),
              disabledBackgroundColor: const Color(0x996155F5),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: widget.isSaving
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
      ],
    ),
  );

  Future<void> _pickYear(bool start) async {
    const firstYear = 1950;
    final lastYear = DateTime.now().year + 10;
    var selected = (start ? _startYear : _endYear) ?? DateTime.now().year;
    selected = selected.clamp(firstYear, lastYear);
    final controller = FixedExtentScrollController(
      initialItem: selected - firstYear,
    );
    final picked = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SizedBox(
        height: 310,
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Hủy'),
                  ),
                  Expanded(
                    child: Text(
                      start ? 'Chọn năm bắt đầu' : 'Chọn năm kết thúc',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext, selected),
                    child: const Text('Xong'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0x1A1A1A1A)),
            Expanded(
              child: CupertinoPicker(
                scrollController: controller,
                itemExtent: 44,
                useMagnifier: true,
                magnification: 1.1,
                onSelectedItemChanged: (index) => selected = firstYear + index,
                children: [
                  for (var year = firstYear; year <= lastYear; year++)
                    Center(child: Text('$year')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (picked == null) return;
    setState(() {
      if (start) {
        _startYear = picked;
      } else {
        _endYear = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_startYear != null && _endYear != null && _endYear! < _startYear!) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Năm kết thúc không được trước năm bắt đầu.'),
        ),
      );
      return;
    }
    await widget.onSave(
      SaveEducationInput(
        school: _school.text.trim(),
        major: _nullable(_major.text),
        status: _status,
        startYear: _startYear,
        endYear: _endYear,
      ),
    );
  }

  static String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static const _inputStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 1,
    fontWeight: FontWeight.w500,
    color: Color(0xCC1A1A1A),
  );

  static final _decoration = InputDecoration(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: _border,
    focusedBorder: _border.copyWith(
      borderSide: const BorderSide(color: Color(0xFF6155F5)),
    ),
  );

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0x331A1A1A)),
  );
}

class _EducationTextField extends StatelessWidget {
  const _EducationTextField({
    required this.controller,
    required this.hintText,
    required this.maxLength,
    this.validator,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLength;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    maxLength: maxLength,
    validator: validator,
    style: _EducationFormCardState._inputStyle,
    decoration: _EducationFormCardState._decoration.copyWith(
      counterText: '',
      hintText: hintText,
      hintStyle: _EducationFormCardState._inputStyle.copyWith(
        color: const Color(0x801A1A1A),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label({required this.text, this.required = false});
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
          : const [],
    ),
    style: const TextStyle(
      fontFamily: 'Inter',
      fontSize: 16,
      height: 1,
      fontWeight: FontWeight.w500,
      color: Color(0xB31A1A1A),
    ),
  );
}

class _YearField extends StatelessWidget {
  const _YearField({
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label;
  final int? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          color: Color(0x991A1A1A),
        ),
      ),
      const SizedBox(height: 5),
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x331A1A1A)),
          ),
          child: Text(
            value?.toString() ?? 'Chọn năm',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xB31A1A1A),
            ),
          ),
        ),
      ),
    ],
  );
}
