import 'package:flutter/material.dart';

import '../../domain/seeker_profile.dart';

class AvailabilitySummaryCard extends StatelessWidget {
  const AvailabilitySummaryCard({
    required this.schedule,
    required this.onClear,
    super.key,
  });

  final Map<WeekDay, Set<AvailabilitySlot>> schedule;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 17, 12, 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .30),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Đã chọn',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ),
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0x991A1A1A),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Xóa tất cả'),
            ),
          ],
        ),
        const SizedBox(height: 5),
        for (var index = 0; index < WeekDay.values.length; index++) ...[
          SizedBox(
            height: 42,
            child: Row(
              children: [
                Text(WeekDay.values[index].label, style: _dayStyle),
                const Spacer(),
                Text(
                  _summary(schedule[WeekDay.values[index]] ?? const {}),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    color: (schedule[WeekDay.values[index]] ?? const {}).isEmpty
                        ? const Color(0x991A1A1A)
                        : const Color(0xFF6155F5),
                  ),
                ),
              ],
            ),
          ),
          if (index != WeekDay.values.length - 1)
            const Divider(height: 1, color: Color(0x141A1A1A)),
        ],
      ],
    ),
  );

  static const _dayStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 1,
    fontWeight: FontWeight.w500,
    color: Color(0xB31A1A1A),
  );

  static String _summary(Set<AvailabilitySlot> slots) {
    if (slots.isEmpty) return 'Không';
    if (slots.length == AvailabilitySlot.values.length) return 'Cả ngày';
    return AvailabilitySlot.values
        .where(slots.contains)
        .map((slot) => slot.label)
        .join(', ');
  }
}
