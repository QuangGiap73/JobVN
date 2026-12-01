import 'package:flutter/material.dart';

import '../../domain/seeker_profile.dart';

class ExperienceSummaryCard extends StatelessWidget {
  const ExperienceSummaryCard({
    required this.experience,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final WorkExperience experience;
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                experience.position,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              if (experience.workplace != null) ...[
                const SizedBox(height: 5),
                Text(experience.workplace!, style: _secondaryStyle),
              ],
              const SizedBox(height: 7),
              Text(_period(experience), style: _secondaryStyle),
              if (experience.description != null) ...[
                const SizedBox(height: 7),
                Text(
                  experience.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _secondaryStyle,
                ),
              ],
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

  static const _secondaryStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 1.25,
    fontWeight: FontWeight.w400,
    color: Color(0x991A1A1A),
  );

  static String _period(WorkExperience item) {
    final start = _displayMonth(item.startMonth) ?? 'Không rõ';
    final end = item.isCurrent
        ? 'Hiện tại'
        : _displayMonth(item.endMonth) ?? 'Không rõ';
    return '$start – $end';
  }

  static String? _displayMonth(String? value) {
    if (value == null) return null;
    final parts = value.split('-');
    return parts.length == 2 ? '${parts[1]}/${parts[0]}' : value;
  }
}
