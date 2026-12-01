import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../domain/seeker_profile.dart';

class ExperienceFormCard extends StatefulWidget {
  const ExperienceFormCard({
    required this.initial,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  final WorkExperience? initial;
  final bool isSaving;
  final Future<bool> Function(SaveExperienceInput input) onSave;
  final VoidCallback? onCancel;

  @override
  State<ExperienceFormCard> createState() => _ExperienceFormCardState();
}

class _ExperienceFormCardState extends State<ExperienceFormCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _position;
  late final TextEditingController _workplace;
  late final TextEditingController _description;
  String? _startMonth;
  String? _endMonth;
  late bool _isCurrent;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _position = TextEditingController(text: initial?.position);
    _workplace = TextEditingController(text: initial?.workplace);
    _description = TextEditingController(text: initial?.description);
    _startMonth = initial?.startMonth;
    _endMonth = initial?.endMonth;
    _isCurrent = initial?.isCurrent ?? false;
  }

  @override
  void dispose() {
    _position.dispose();
    _workplace.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1A1A1A1A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.initial == null
                      ? 'Thông tin công việc'
                      : 'Chỉnh sửa kinh nghiệm',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              if (widget.onCancel != null)
                IconButton(
                  onPressed: widget.onCancel,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          const SizedBox(height: 15),
          _FieldLabel(text: 'Vị trí công việc', required: true),
          const SizedBox(height: 8),
          _ExperienceTextField(
            controller: _position,
            hintText: 'Nhập vị trí công việc',
            maxLength: 150,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Vui lòng nhập vị trí công việc.'
                : null,
          ),
          const SizedBox(height: 14),
          const _FieldLabel(text: 'Nơi làm việc'),
          const SizedBox(height: 8),
          _ExperienceTextField(
            controller: _workplace,
            hintText: 'Nhập nơi làm việc',
            maxLength: 200,
          ),
          const SizedBox(height: 14),
          const _FieldLabel(text: 'Thời gian'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MonthField(
                  label: 'Bắt đầu',
                  value: _startMonth,
                  onTap: () => _pickMonth(true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MonthField(
                  label: 'Kết thúc',
                  value: _endMonth,
                  enabled: !_isCurrent,
                  onTap: () => _pickMonth(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          InkWell(
            onTap: () => setState(() {
              _isCurrent = !_isCurrent;
              if (_isCurrent) _endMonth = null;
            }),
            child: Row(
              children: [
                Checkbox(
                  value: _isCurrent,
                  onChanged: (value) => setState(() {
                    _isCurrent = value ?? false;
                    if (_isCurrent) _endMonth = null;
                  }),
                  visualDensity: VisualDensity.compact,
                  activeColor: const Color(0xFF6155F5),
                ),
                const Text(
                  'Tôi đang làm việc tại đây',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0xB31A1A1A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          const _FieldLabel(text: 'Mô tả công việc'),
          const SizedBox(height: 8),
          _ExperienceTextField(
            controller: _description,
            hintText: 'Mô tả công việc bạn đã thực hiện',
            maxLength: 2000,
            minLines: 1,
            maxLines: 4,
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
    ),
  );

  Future<void> _pickMonth(bool start) async {
    if (!start && _isCurrent) return;
    final current =
        _parseMonth(start ? _startMonth : _endMonth) ?? DateTime.now();
    const firstYear = 1970;
    final lastYear = DateTime.now().year + 5;
    var selectedMonth = current.month;
    var selectedYear = current.year.clamp(firstYear, lastYear);
    final monthController = FixedExtentScrollController(
      initialItem: selectedMonth - 1,
    );
    final yearController = FixedExtentScrollController(
      initialItem: selectedYear - firstYear,
    );
    final picked = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SizedBox(
        height: 320,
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
                      start ? 'Chọn tháng bắt đầu' : 'Chọn tháng kết thúc',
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
                    onPressed: () => Navigator.pop(
                      sheetContext,
                      '${selectedYear.toString().padLeft(4, '0')}-${selectedMonth.toString().padLeft(2, '0')}',
                    ),
                    child: const Text('Xong'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0x1A1A1A1A)),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: monthController,
                      itemExtent: 42,
                      useMagnifier: true,
                      magnification: 1.08,
                      onSelectedItemChanged: (index) =>
                          selectedMonth = index + 1,
                      children: [
                        for (var month = 1; month <= 12; month++)
                          Center(child: Text('Tháng $month')),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: yearController,
                      itemExtent: 42,
                      useMagnifier: true,
                      magnification: 1.08,
                      onSelectedItemChanged: (index) =>
                          selectedYear = firstYear + index,
                      children: [
                        for (var year = firstYear; year <= lastYear; year++)
                          Center(child: Text('$year')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    monthController.dispose();
    yearController.dispose();
    if (picked == null) return;
    setState(() {
      if (start) {
        _startMonth = picked;
      } else {
        _endMonth = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_startMonth != null &&
        _endMonth != null &&
        _endMonth!.compareTo(_startMonth!) < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tháng kết thúc không được trước tháng bắt đầu.'),
        ),
      );
      return;
    }
    final saved = await widget.onSave(
      SaveExperienceInput(
        position: _position.text.trim(),
        workplace: _nullable(_workplace.text),
        startMonth: _startMonth,
        endMonth: _endMonth,
        isCurrent: _isCurrent,
        description: _nullable(_description.text),
      ),
    );
    if (saved && mounted) FocusManager.instance.primaryFocus?.unfocus();
  }

  static String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _parseMonth(String? value) {
    final parts = value?.split('-');
    if (parts == null || parts.length != 2) return null;
    return DateTime.tryParse('${parts[0]}-${parts[1]}-01');
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, this.required = false});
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

class _ExperienceTextField extends StatelessWidget {
  const _ExperienceTextField({
    required this.controller,
    required this.hintText,
    required this.maxLength,
    this.validator,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLength;
  final String? Function(String?)? validator;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: TextFormField(
        controller: controller,
        maxLength: maxLength,
        minLines: minLines,
        maxLines: maxLines,
        keyboardType: isMultiline
            ? TextInputType.multiline
            : TextInputType.text,
        textInputAction: isMultiline
            ? TextInputAction.newline
            : TextInputAction.next,
        validator: validator,
        style: _textStyle,
        decoration: InputDecoration(
          counterText: '',
          hintText: hintText,
          hintStyle: _textStyle.copyWith(color: const Color(0x801A1A1A)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: _border,
          focusedBorder: _border.copyWith(
            borderSide: const BorderSide(color: Color(0xFF6155F5)),
          ),
          errorBorder: _border.copyWith(
            borderSide: const BorderSide(color: Color(0xFFFF4848)),
          ),
        ),
      ),
    );
  }

  static const _textStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 1,
    fontWeight: FontWeight.w500,
    color: Color(0xCC1A1A1A),
  );

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0x331A1A1A)),
  );
}

class _MonthField extends StatelessWidget {
  const _MonthField({
    required this.label,
    required this.value,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final bool enabled;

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
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? Colors.white : const Color(0x0D1A1A1A),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x331A1A1A)),
          ),
          child: Text(
            enabled ? _display(value) : 'Hiện tại',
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

  static String _display(String? value) {
    if (value == null) return 'MM/YYYY';
    final parts = value.split('-');
    return parts.length == 2 ? '${parts[1]}/${parts[0]}' : value;
  }
}
