import 'package:flutter/material.dart';

import '../../domain/my_application.dart';

class ApplicationStatusText extends StatelessWidget {
  const ApplicationStatusText({
    super.key,
    required this.status,
    this.fontSize = 15,
  });
  final ApplicationStatus status;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Text(
    label(status),
    style: TextStyle(
      fontFamily: 'Inter',
      fontSize: fontSize,
      height: 1,
      fontWeight: FontWeight.w500,
      color: color(status),
    ),
  );

  static String label(ApplicationStatus status) => switch (status) {
    ApplicationStatus.submitted => 'Đã gửi',
    ApplicationStatus.viewed => 'Đã xem',
    ApplicationStatus.suitable => 'Phù hợp',
    ApplicationStatus.unsuitable => 'Chưa phù hợp',
  };

  static Color color(ApplicationStatus status) => switch (status) {
    ApplicationStatus.submitted => const Color(0xFFF59E0B),
    ApplicationStatus.viewed => const Color(0xFF6155F5),
    ApplicationStatus.suitable => const Color(0xFF16A34A),
    ApplicationStatus.unsuitable => const Color(0xFFFF3B30),
  };
}
