import 'package:flutter/material.dart';

import '../../domain/my_application.dart';
import 'application_status_text.dart';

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
        _statusTile(null, 'Tất cả', widget.counts.total),
        for (final status in ApplicationStatus.values)
          _statusTile(
            status,
            ApplicationStatusText.label(status),
            widget.counts.forStatus(status),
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

  Widget _statusTile(ApplicationStatus? status, String label, int count) =>
      RadioGroup<ApplicationStatus?>(
        groupValue: _status,
        onChanged: (value) => setState(() => _status = value),
        child: RadioListTile<ApplicationStatus?>(
          value: status,
          title: Text(label),
          secondary: Text('$count'),
          contentPadding: EdgeInsets.zero,
          dense: true,
        ),
      );
}
