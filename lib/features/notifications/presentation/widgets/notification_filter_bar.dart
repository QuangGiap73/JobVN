import 'package:flutter/material.dart';

import '../../domain/notification_models.dart';

class NotificationFilterBar extends StatelessWidget {
  const NotificationFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final NotificationCategory selected;
  final ValueChanged<NotificationCategory> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const BouncingScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Row(
      children: [
        _chip(NotificationCategory.all, 'Tất cả', showArrow: true),
        _chip(NotificationCategory.unread, 'Chưa đọc'),
        _chip(NotificationCategory.jobs, 'Việc làm', showArrow: true),
        _chip(
          NotificationCategory.applications,
          'Trạng thái hồ sơ',
          showArrow: true,
        ),
        _chip(NotificationCategory.system, 'Hệ thống'),
      ],
    ),
  );

  Widget _chip(
    NotificationCategory value,
    String label, {
    bool showArrow = false,
  }) {
    final active = value == selected;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: active,
        onSelected: (_) => onSelected(value),
        showCheckmark: false,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            if (showArrow) ...[
              const SizedBox(width: 3),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: active
                    ? const Color(0xFF6155F5)
                    : const Color(0xCC1A1A1A),
              ),
            ],
          ],
        ),
        labelStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: active ? const Color(0xFF6155F5) : const Color(0xCC1A1A1A),
        ),
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFFE6E2FF),
        side: BorderSide(
          color: active ? const Color(0xFF6155F5) : const Color(0x1F1A1A1A),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
