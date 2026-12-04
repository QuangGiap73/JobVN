import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../home/domain/home_models.dart';
import '../state/saved_jobs_state.dart';

class SavedJobsFilterPage extends StatefulWidget {
  const SavedJobsFilterPage({super.key, required this.initial});
  final SavedJobsFilter initial;

  @override
  State<SavedJobsFilterPage> createState() => _SavedJobsFilterPageState();
}

class _SavedJobsFilterPageState extends State<SavedJobsFilterPage> {
  late Set<JobWorkType> workTypes = {...widget.initial.workTypes};
  late Set<JobTermType> termTypes = {...widget.initial.termTypes};
  late Set<String> categories = {...widget.initial.categories};
  late Set<String> shifts = {...widget.initial.shifts};
  late double? distance = widget.initial.maxDistanceKm;
  late SavedJobsSort sort = widget.initial.sort;
  late final TextEditingController wageMin = TextEditingController(
    text: _money(widget.initial.wageMin),
  );
  late final TextEditingController wageMax = TextEditingController(
    text: _money(widget.initial.wageMax),
  );

  static const categoryOptions = {
    'phục vụ': 'Phục vụ',
    'bán hàng': 'Bán hàng',
    'dọn dẹp': 'Dọn dẹp',
    'sự kiện': 'Sự kiện',
    'kho hàng': 'Kho hàng',
    'bốc xếp': 'Bốc xếp',
    'giao hàng': 'Giao hàng',
    'gia sư': 'Gia sư',
    'khác': 'Khác',
  };

  @override
  void dispose() {
    wageMin.dispose();
    wageMax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF9F9FC),
    appBar: AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFFF9F9FC),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 20,
      title: const Text(
        'Lọc việc làm đã lưu',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A1A),
        ),
      ),
      actions: [
        IconButton(
          onPressed: context.pop,
          icon: const Icon(Icons.close_rounded, size: 28),
        ),
        const SizedBox(width: 8),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, indent: 20, endIndent: 20),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
      children: [
        _section(
          'Hình thức làm việc',
          _wrap([
            _chip('Tất cả', workTypes.isEmpty, () => setState(workTypes.clear)),
            _chip(
              'Toàn thời gian',
              workTypes.contains(JobWorkType.fullTime),
              () => _toggleWork(JobWorkType.fullTime),
            ),
            _chip(
              'Bán thời gian',
              workTypes.contains(JobWorkType.partTime),
              () => _toggleWork(JobWorkType.partTime),
            ),
            _chip(
              'Theo công việc',
              workTypes.contains(JobWorkType.perTask),
              () => _toggleWork(JobWorkType.perTask),
            ),
          ]),
        ),
        _section(
          'Tính chất công việc',
          _wrap([
            _chip(
              'Ngắn hạn',
              termTypes.contains(JobTermType.shortTerm),
              () => _toggleTerm(JobTermType.shortTerm),
            ),
            _chip(
              'Dài hạn',
              termTypes.contains(JobTermType.longTerm),
              () => _toggleTerm(JobTermType.longTerm),
            ),
          ]),
        ),
        _section(
          'Loại công việc',
          _wrap([
            for (final option in categoryOptions.entries)
              _chip(
                option.value,
                categories.contains(option.key),
                () => _toggle(categories, option.key),
              ),
          ]),
        ),
        _section(
          'Ca làm việc',
          _wrap([
            _chip(
              'Ca sáng',
              shifts.contains('sáng'),
              () => _toggle(shifts, 'sáng'),
            ),
            _chip(
              'Ca chiều',
              shifts.contains('chiều'),
              () => _toggle(shifts, 'chiều'),
            ),
            _chip(
              'Ca tối',
              shifts.contains('tối'),
              () => _toggle(shifts, 'tối'),
            ),
          ]),
        ),
        _section(
          'Khu vực & khoảng cách',
          _wrap([
            _chip(
              'Không giới hạn',
              distance == null,
              () => setState(() => distance = null),
            ),
            _chip('3km', distance == 3, () => setState(() => distance = 3)),
            _chip('6km', distance == 6, () => setState(() => distance = 6)),
            _chip('10km', distance == 10, () => setState(() => distance = 10)),
          ]),
        ),
        _section(
          'Mức lương mong muốn',
          Row(
            children: [
              Expanded(child: _moneyField(wageMin, 'Từ')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('–'),
              ),
              Expanded(child: _moneyField(wageMax, 'Đến')),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 16, bottom: 4),
          child: Text('Sắp xếp theo', style: _headingStyle),
        ),
        _wrap([
          _sortChip('Mới nhất', SavedJobsSort.newest),
          _sortChip('Gần nhất', SavedJobsSort.nearest),
          _sortChip('Lương cao nhất', SavedJobsSort.highestWage),
        ]),
      ],
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: Color(0xFFF9F9FC),
          border: Border(top: BorderSide(color: Color(0x141A1A1A))),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _clear,
                style: _buttonStyle(Colors.transparent),
                child: const Text('Xóa lọc'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _apply,
                style: _buttonStyle(const Color(0xFF6155F5)),
                child: const Text('Áp dụng'),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _moneyField(TextEditingController controller, String hint) =>
      TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          hintText: hint,
          suffixText: 'đ',
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x241A1A1A)),
          ),
        ),
      );

  Widget _section(String title, Widget child) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0x141A1A1A))),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _headingStyle),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );

  Widget _wrap(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);

  Widget _chip(String label, bool selected, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFE5E1FF) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? Colors.transparent : const Color(0x241A1A1A),
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          height: 1.2,
          fontWeight: FontWeight.w500,
          color: selected ? const Color(0xFF6155F5) : const Color(0xB31A1A1A),
        ),
      ),
    ),
  );

  Widget _sortChip(String label, SavedJobsSort value) =>
      _chip(label, sort == value, () => setState(() => sort = value));

  void _toggleWork(JobWorkType value) => setState(
    () => workTypes.contains(value)
        ? workTypes.remove(value)
        : workTypes.add(value),
  );
  void _toggleTerm(JobTermType value) => setState(
    () => termTypes.contains(value)
        ? termTypes.remove(value)
        : termTypes.add(value),
  );
  void _toggle(Set<String> values, String value) => setState(
    () => values.contains(value) ? values.remove(value) : values.add(value),
  );

  void _clear() => setState(() {
    workTypes.clear();
    termTypes.clear();
    categories.clear();
    shifts.clear();
    distance = null;
    wageMin.clear();
    wageMax.clear();
    sort = SavedJobsSort.newest;
  });

  void _apply() {
    final min = _parseMoney(wageMin.text);
    final max = _parseMoney(wageMax.text);
    if (min != null && max != null && min > max) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mức lương tối thiểu không được lớn hơn tối đa.'),
        ),
      );
      return;
    }
    context.pop(
      SavedJobsFilter(
        workTypes: Set.unmodifiable(workTypes),
        termTypes: Set.unmodifiable(termTypes),
        categories: Set.unmodifiable(categories),
        shifts: Set.unmodifiable(shifts),
        maxDistanceKm: distance,
        wageMin: min,
        wageMax: max,
        sort: sort,
      ),
    );
  }

  double? _parseMoney(String value) =>
      value.trim().isEmpty ? null : double.tryParse(value.trim());
  static String _money(double? value) =>
      value == null ? '' : value.round().toString();

  ButtonStyle _buttonStyle(Color color) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
    backgroundColor: WidgetStatePropertyAll(color),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static const _headingStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Color(0xFF1A1A1A),
  );
}
