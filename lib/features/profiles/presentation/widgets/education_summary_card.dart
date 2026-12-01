import 'package:flutter/material.dart';

import '../../domain/seeker_profile.dart';

class EducationSummaryCard extends StatelessWidget {
  const EducationSummaryCard({
    required this.education,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Education education;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .30),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.school_outlined, size: 22, color: Color(0xCC1A1A1A)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(education.school, style: _titleStyle),
              if (education.major != null) ...[
                const SizedBox(height: 5),
                Text(education.major!, style: _secondaryStyle),
              ],
              const SizedBox(height: 6),
              Text(
                [
                  if (education.status != null) education.status!.label,
                  if (education.startYear != null || education.endYear != null)
                    '${education.startYear ?? '—'} – ${education.endYear ?? '—'}',
                ].join(' • '),
                style: _secondaryStyle,
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.more_vert_rounded, color: Color(0xB31A1A1A)),
          onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
            PopupMenuItem(value: 'delete', child: Text('Xóa')),
          ],
        ),
      ],
    ),
  );

  static const _titleStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: Color(0xFF1A1A1A),
  );

  static const _secondaryStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 1.25,
    color: Color(0x991A1A1A),
  );
}
