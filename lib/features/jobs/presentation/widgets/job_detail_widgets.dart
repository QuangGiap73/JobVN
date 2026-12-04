import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../home/domain/home_models.dart';
import '../../domain/job_detail.dart';

const detailPurple = Color(0xFF6155F5);
const detailText = Color(0xFF1A1A1A);
const _sectionTitleStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 16,
  height: 1,
  fontWeight: FontWeight.w600,
  color: detailText,
);

class JobDetailOverview extends StatelessWidget {
  const JobDetailOverview({super.key, required this.job});
  final JobDetail job;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _EmployerLogo(job: job),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title, style: _textStyle(18, FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    job.employer.displayName ?? 'Nhà tuyển dụng',
                    style: _textStyle(16, FontWeight.w500, 0xB3),
                  ),
                ],
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Color(0x0D1A1A1A),
                shape: BoxShape.circle,
              ),
              child: Icon(
                job.viewer?.saved == true
                    ? AppIcons.savedSelected
                    : AppIcons.saved,
                size: 21,
                color: job.viewer?.saved == true
                    ? detailPurple
                    : const Color(0xB31A1A1A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _salary(job),
                style: const TextStyle(color: detailPurple),
              ),
              TextSpan(text: _wageUnit(job.wageUnit)),
            ],
          ),
          style: _textStyle(16, FontWeight.w500, 0xB3),
        ),
        if (job.workTypes.isNotEmpty || job.termType != null) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                if (job.termType != null)
                  _DetailChip(label: _termType(job.termType!)),
                for (var index = 0; index < job.workTypes.length; index++) ...[
                  if (job.termType != null || index > 0)
                    const SizedBox(width: 12),
                  _DetailChip(label: _workType(job.workTypes[index])),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(AppIcons.location, size: 16),
            const SizedBox(width: 3),
            Expanded(
              child: Text(
                _shortLocation(job),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _textStyle(14, FontWeight.w500, 0xB3),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class JobTextSection extends StatelessWidget {
  const JobTextSection({super.key, required this.title, required this.content});
  final String title;
  final String? content;

  @override
  Widget build(BuildContext context) {
    final lines = _contentLines(content);
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _sectionTitleStyle),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < lines.length; index++) ...[
                _BulletText(text: lines[index]),
                if (index != lines.length - 1) const SizedBox(height: 5),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class JobLocationSection extends StatelessWidget {
  const JobLocationSection({super.key, required this.job});
  final JobDetail job;

  @override
  Widget build(BuildContext context) {
    final address = [
      job.workAddress,
      job.wardName,
      job.provinceName,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).toSet();
    if (address.isEmpty) return const SizedBox.shrink();
    final approximate = job.locationPrecision == LocationPrecision.approximate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Địa điểm làm việc', style: _sectionTitleStyle),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BulletText(text: address.join(', ')),
              if (approximate) ...[
                const SizedBox(height: 6),
                Text(
                  'Vị trí hiển thị là ước tính.',
                  style: _textStyle(12, FontWeight.w500, 0x99),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class JobScheduleSection extends StatelessWidget {
  const JobScheduleSection({super.key, required this.job});
  final JobDetail job;

  @override
  Widget build(BuildContext context) {
    final rows = <String>[
      if (job.scheduleText?.trim().isNotEmpty == true) job.scheduleText!.trim(),
      for (final interval in job.workIntervals) _interval(interval),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Thời gian làm việc', style: _sectionTitleStyle),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final row in rows) _BulletText(text: row)],
          ),
        ),
      ],
    );
  }
}

class JobGeneralInformation extends StatelessWidget {
  const JobGeneralInformation({super.key, required this.job});
  final JobDetail job;

  @override
  Widget build(BuildContext context) {
    final deadline = job.applicationDeadline ?? job.effectiveEndAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Thông tin chung', style: _sectionTitleStyle),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Wrap(
            runSpacing: 14,
            children: [
              if (deadline != null)
                _InfoItem(
                  icon: Icons.schedule_outlined,
                  label: 'Hạn ứng tuyển',
                  value: _date(deadline),
                ),
              if (job.headcount != null)
                _InfoItem(
                  icon: Icons.group_outlined,
                  label: 'Số lượng cần tuyển',
                  value: '${job.headcount} người',
                ),
              if (job.workTypes.isNotEmpty)
                _InfoItem(
                  icon: Icons.work_outline_rounded,
                  label: 'Loại hình làm việc',
                  value: job.workTypes.map(_workType).join(', '),
                ),
              if (job.termType != null)
                _InfoItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Tính chất công việc',
                  value: _termType(job.termType!),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class JobEmployerSection extends StatelessWidget {
  const JobEmployerSection({super.key, required this.job, required this.onTap});
  final JobDetail job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Nhà tuyển dụng', style: _sectionTitleStyle),
      const SizedBox(height: 6),
      Material(
        color: Colors.white.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                _EmployerLogo(job: job),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    job.employer.displayName ?? 'Nhà tuyển dụng',
                    style: _textStyle(15, FontWeight.w600),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 58) / 2,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: const Color(0xB31A1A1A)),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  color: Color(0xCC1A1A1A),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  color: detailText,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    height: 30,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0x246155F5),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      maxLines: 1,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        height: 1,
        fontWeight: FontWeight.w500,
        color: detailPurple,
      ),
    ),
  );
}

class _EmployerLogo extends StatelessWidget {
  const _EmployerLogo({required this.job});
  final JobDetail job;
  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0x141A1A1A)),
    ),
    child: job.employer.logoUrl?.isNotEmpty == true
        ? Image.network(
            job.employer.logoUrl!,
            fit: BoxFit.cover,
            cacheWidth: 144,
            errorBuilder: (_, _, _) => const Icon(Icons.business_outlined),
          )
        : const Icon(Icons.business_outlined),
  );
}

class _BulletText extends StatelessWidget {
  const _BulletText({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: SizedBox(
          width: 4,
          height: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: detailText,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Color(0xCC1A1A1A),
          ),
        ),
      ),
    ],
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white.withValues(alpha: .78),
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: const Color(0x141A1A1A)),
);

TextStyle _textStyle(
  double size,
  FontWeight weight, [
  int alpha = 0xFF,
  Color? color,
]) => TextStyle(
  fontFamily: 'Inter',
  fontSize: size,
  height: 1.25,
  fontWeight: weight,
  color: color ?? detailText.withAlpha(alpha),
);

List<String> _contentLines(String? value) => value == null
    ? const []
    : value
          .split(RegExp(r'[\r\n]+'))
          .map((line) => line.replaceFirst(RegExp(r'^\s*[-•*]\s*'), '').trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);

String _workType(JobWorkType type) => switch (type) {
  JobWorkType.fullTime => 'Toàn thời gian',
  JobWorkType.partTime => 'Bán thời gian',
  JobWorkType.perTask => 'Theo công việc',
  JobWorkType.unknown => 'Khác',
};
String _termType(JobTermType type) => switch (type) {
  JobTermType.shortTerm => 'Thời vụ',
  JobTermType.longTerm => 'Dài hạn',
  JobTermType.unknown => 'Khác',
};
String _wageUnit(WageUnit? unit) => switch (unit) {
  WageUnit.hour => '/giờ',
  WageUnit.session => '/buổi',
  WageUnit.day => '/ngày',
  WageUnit.month => '/tháng',
  WageUnit.task => '/việc',
  _ => '',
};
String _salary(JobDetail job) {
  String number(double value) {
    final digits = value.round().toString();
    return digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  }

  if (job.wageAmount != null) return '${number(job.wageAmount!)}đ';
  if (job.wageMin != null && job.wageMax != null) {
    return '${number(job.wageMin!)}–${number(job.wageMax!)}đ';
  }
  if (job.wageMin != null) return 'Từ ${number(job.wageMin!)}đ';
  if (job.wageMax != null) return 'Đến ${number(job.wageMax!)}đ';
  return 'Thỏa thuận';
}

String _shortLocation(JobDetail job) {
  final ward = job.wardName?.trim().replaceFirst(
    RegExp(r'^(phường|xã|thị trấn)\s+', caseSensitive: false),
    '',
  );
  final province = job.provinceName?.trim().replaceFirst(
    RegExp(r'^(thành phố|tỉnh)\s+', caseSensitive: false),
    '',
  );
  final parts = [
    ward,
    province,
  ].whereType<String>().where((item) => item.isNotEmpty).toList();
  final place = parts.isEmpty ? 'Chưa cập nhật địa điểm' : parts.join(', ');
  return job.distanceKm == null ? place : '$place • ${job.distanceKm} km';
}

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
String _interval(JobWorkInterval interval) {
  final sameDay =
      interval.startAt.year == interval.endAt.year &&
      interval.startAt.month == interval.endAt.month &&
      interval.startAt.day == interval.endAt.day;
  return sameDay
      ? '${_date(interval.startAt)}, ${_time(interval.startAt)} – ${_time(interval.endAt)}'
      : '${_date(interval.startAt)} ${_time(interval.startAt)} – ${_date(interval.endAt)} ${_time(interval.endAt)}';
}
