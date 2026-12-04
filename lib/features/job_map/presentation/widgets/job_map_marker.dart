import 'package:flutter/material.dart';

import '../../../home/domain/home_models.dart';
import '../../domain/job_map_models.dart';

class JobMapMarkerBubble extends StatelessWidget {
  const JobMapMarkerBubble({
    super.key,
    required this.point,
    required this.onTap,
    this.job,
  });
  final JobMapPoint point;
  final JobCard? job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x24000000),
                  blurRadius: 7,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 6, 8, 6),
              child: Row(
                children: [
                  const SizedBox.square(
                    dimension: 27,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xFF6155F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.work_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job?.title ?? point.categoryName ?? 'Việc làm',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            height: 1.1,
                            fontWeight: FontWeight.w500,
                            color: Color(0x991A1A1A),
                          ),
                        ),
                        Text(
                          _wage(job),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            height: 1.1,
                            color: Color(0xFF6155F5),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _distance(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 9,
                            height: 1.1,
                            color: Color(0xCC1A1A1A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(
          width: 16,
          height: 7,
          child: CustomPaint(painter: _MarkerPointerPainter()),
        ),
      ],
    ),
  );

  String _distance() => point.distanceKm == null
      ? 'Chưa rõ khoảng cách'
      : '${point.distanceKm!.toStringAsFixed(1)}km';

  static String _wage(JobCard? job) {
    if (job == null) return 'Đang cập nhật';
    final amount = job.wageAmount;
    final min = job.wageMin;
    final max = job.wageMax;
    final wage = amount != null
        ? _formatAmount(amount)
        : min != null && max != null
        ? '${_formatAmount(min)}-${_formatAmount(max)}'
        : _formatAmount(min ?? max);
    if (wage.isEmpty) return 'Thỏa thuận';
    final unit = _unit(job.wageUnit);
    return unit.isEmpty ? wage : '$wage/$unit';
  }

  static String _formatAmount(double? value) {
    if (value == null) return '';
    final digits = value.round().toString();
    return '${digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}đ';
  }

  static String _unit(WageUnit? unit) => switch (unit) {
    WageUnit.hour => 'giờ',
    WageUnit.session => 'buổi',
    WageUnit.day => 'ngày',
    WageUnit.month => 'tháng',
    WageUnit.task => 'việc',
    _ => '',
  };
}

class _MarkerPointerPainter extends CustomPainter {
  const _MarkerPointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawShadow(path, const Color(0x33000000), 3, false);
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class JobMapClusterMarker extends StatelessWidget {
  const JobMapClusterMarker({
    super.key,
    required this.count,
    required this.onTap,
  });
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: const Color(0xFF6155F5),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x806155F5), width: 4),
        boxShadow: const [
          BoxShadow(color: Color(0x406155F5), blurRadius: 9, spreadRadius: 1),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ),
  );
}
