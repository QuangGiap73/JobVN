import 'package:flutter/material.dart';

import '../../domain/seeker_profile.dart';

class AvailabilityEditorCard extends StatelessWidget {
  const AvailabilityEditorCard({
    required this.selectedDay,
    required this.schedule,
    required this.onDaySelected,
    required this.onSlotToggled,
    super.key,
  });

  final WeekDay selectedDay;
  final Map<WeekDay, Set<AvailabilitySlot>> schedule;
  final ValueChanged<WeekDay> onDaySelected;
  final ValueChanged<AvailabilitySlot> onSlotToggled;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 18, 12, 17),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .30),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Chọn ngày trong tuần', style: _headingStyle),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var index = 0; index < WeekDay.values.length; index++) ...[
              Expanded(
                child: _DayButton(
                  day: WeekDay.values[index],
                  selected: selectedDay == WeekDay.values[index],
                  hasSchedule:
                      (schedule[WeekDay.values[index]] ?? const {}).isNotEmpty,
                  onTap: () => onDaySelected(WeekDay.values[index]),
                ),
              ),
              if (index != WeekDay.values.length - 1) const SizedBox(width: 7),
            ],
          ],
        ),
        const SizedBox(height: 17),
        const Text('Buổi rảnh', style: _labelStyle),
        const SizedBox(height: 10),
        Row(
          children: [
            for (
              var index = 0;
              index < AvailabilitySlot.values.length;
              index++
            ) ...[
              Expanded(
                child: _SlotButton(
                  slot: AvailabilitySlot.values[index],
                  selected: (schedule[selectedDay] ?? const {}).contains(
                    AvailabilitySlot.values[index],
                  ),
                  onTap: () => onSlotToggled(AvailabilitySlot.values[index]),
                ),
              ),
              if (index != AvailabilitySlot.values.length - 1)
                const SizedBox(width: 10),
            ],
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Có thể chọn nhiều buổi cho cùng 1 ngày',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w400,
            color: Color(0x991A1A1A),
          ),
        ),
      ],
    ),
  );

  static const _headingStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w600,
    color: Color(0xFF1A1A1A),
  );

  static const _labelStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 1,
    fontWeight: FontWeight.w500,
    color: Color(0xCC1A1A1A),
  );
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.day,
    required this.selected,
    required this.hasSchedule,
    required this.onTap,
  });

  final WeekDay day;
  final bool selected;
  final bool hasSchedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(9),
    child: Container(
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? const Color(0x296155F5) : Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: selected ? const Color(0x336155F5) : const Color(0x261A1A1A),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            day.label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              height: 1,
              fontWeight: FontWeight.w500,
              color: selected
                  ? const Color(0xFF6155F5)
                  : const Color(0xB31A1A1A),
            ),
          ),
          if (hasSchedule && !selected)
            const Positioned(
              bottom: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF6155F5),
                ),
                child: SizedBox(width: 4, height: 4),
              ),
            ),
        ],
      ),
    ),
  );
}

class _SlotButton extends StatelessWidget {
  const _SlotButton({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final AvailabilitySlot slot;
  final bool selected;
  final VoidCallback onTap;

  IconData get icon => switch (slot) {
    AvailabilitySlot.morning => Icons.wb_twilight_outlined,
    AvailabilitySlot.afternoon => Icons.light_mode_outlined,
    AvailabilitySlot.evening => Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      height: 58,
      decoration: BoxDecoration(
        color: selected ? const Color(0x296155F5) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? const Color(0x336155F5) : const Color(0x261A1A1A),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 21,
            color: selected ? const Color(0xFF6155F5) : const Color(0xB31A1A1A),
          ),
          const SizedBox(height: 5),
          Text(
            slot.label,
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
        ],
      ),
    ),
  );
}
