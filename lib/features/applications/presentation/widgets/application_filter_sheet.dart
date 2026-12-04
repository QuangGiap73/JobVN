import 'package:flutter/material.dart';

import '../../domain/my_application.dart';

class ApplicationFilterResult {
  const ApplicationFilterResult({required this.status, required this.sort});
  final ApplicationStatus? status;
  final ApplicationSort sort;
}

class ApplicationFilterSheet extends StatefulWidget {
  const ApplicationFilterSheet({
    super.key,
    required this.initialStatus,
    required this.initialSort,
    required this.counts,
  });
  final ApplicationStatus? initialStatus;
  final ApplicationSort initialSort;
  final ApplicationStatusCounts counts;

  static Future<ApplicationFilterResult?> show(
    BuildContext context, {
    required ApplicationStatus? status,
    required ApplicationSort sort,
    required ApplicationStatusCounts counts,
  }) => showModalBottomSheet<ApplicationFilterResult>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFF9F9FC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ApplicationFilterSheet(
      initialStatus: status,
      initialSort: sort,
      counts: counts,
    ),
  );

  @override
  State<ApplicationFilterSheet> createState() => _ApplicationFilterSheetState();
}

class _ApplicationFilterSheetState extends State<ApplicationFilterSheet> {
  late ApplicationStatus? _status = widget.initialStatus;
  late ApplicationSort _sort = widget.initialSort;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0x331A1A1A),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Lọc đơn ứng tuyển',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Trạng thái',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _statusChip(null, 'Tất cả'),
                const SizedBox(width: 7),
                _statusChip(ApplicationStatus.submitted, 'Đã gửi'),
                const SizedBox(width: 7),
                _statusChip(ApplicationStatus.viewed, 'Đã xem'),
                const SizedBox(width: 7),
                _statusChip(ApplicationStatus.suitable, 'Phù hợp'),
              ],
            ),
            const SizedBox(height: 8),
            _statusChip(ApplicationStatus.unsuitable, 'Chưa phù hợp'),
          ],
        ),
        const Divider(height: 24),
        const Text(
          'Sắp xếp',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        RadioGroup<ApplicationSort>(
          groupValue: _sort,
          onChanged: (value) => setState(() => _sort = value!),
          child: Column(
            children: [
              RadioListTile(
                value: ApplicationSort.newest,
                title: const Text('Mới nhất'),
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile(
                value: ApplicationSort.oldest,
                title: const Text('Cũ nhất'),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: () => Navigator.of(
              context,
            ).pop(ApplicationFilterResult(status: _status, sort: _sort)),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF6155F5),
            ),
            child: const Text('Áp dụng'),
          ),
        ),
      ],
    ),
  );

  Widget _statusChip(ApplicationStatus? status, String label) {
    final selected = _status == status;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _status = status),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE5E1FF) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? const Color(0x00FFFFFF)
                  : const Color(0x241A1A1A),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1,
              fontWeight: FontWeight.w500,
              color: selected
                  ? const Color(0xFF6155F5)
                  : const Color(0xB31A1A1A),
            ),
          ),
        ),
      ),
    );
  }
}
