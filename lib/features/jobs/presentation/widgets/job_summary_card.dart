import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../home/domain/home_models.dart';

class JobSummaryCard extends StatelessWidget {
  const JobSummaryCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onSaveTap,
    this.saving = false,
    this.compact = false,
  });

  final JobCard job;
  final VoidCallback onTap;
  final VoidCallback onSaveTap;
  final bool saving;
  final bool compact;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(compact ? 16 : 20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(compact ? 16 : 20),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(compact ? 10 : 12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0x1A1A1A1A)),
          borderRadius: BorderRadius.circular(compact ? 16 : 20),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _JobLogo(job: job, compact: compact),
                SizedBox(width: compact ? 9 : 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: compact ? 14 : 16,
                          height: compact ? 1.15 : 19 / 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      SizedBox(height: compact ? 3 : 4),
                      SizedBox(
                        width: double.infinity,
                        height: compact ? 15 : 17,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _employerName(job),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: compact ? 12 : 14,
                              height: 1,
                              fontWeight: FontWeight.w500,
                              color: Color(0xB31A1A1A),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: compact ? 6 : 10),
                _SaveJobButton(
                  saved: job.saved == true,
                  loading: saving,
                  onTap: onSaveTap,
                  compact: compact,
                ),
              ],
            ),
            SizedBox(height: compact ? 8 : 10),
            SizedBox(
              height: compact ? 16 : 19,
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: _JobSalaryText(job: job, compact: compact),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _JobLocationText(job: job, compact: compact),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static String _employerName(JobCard job) {
    final name = job.employer.displayName?.trim();
    return name == null || name.isEmpty ? 'Nhà tuyển dụng' : name;
  }
}

class _JobLogo extends StatelessWidget {
  const _JobLogo({required this.job, required this.compact});

  final JobCard job;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final url = job.employer.logoUrl;
    return Container(
      width: compact ? 38 : 48,
      height: compact ? 38 : 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 9 : 12),
        border: Border.all(color: const Color(0x141A1A1A)),
      ),
      child: url == null || url.trim().isEmpty
          ? _LogoFallback(name: job.employer.displayName ?? job.title)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  _LogoFallback(name: job.employer.displayName ?? job.title),
            ),
    );
  }
}

class _LogoFallback extends StatelessWidget {
  const _LogoFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final normalized = name.toLowerCase();
    if (normalized.contains('costa')) {
      return const Center(
        child: Text(
          'COSTA',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 8,
            fontWeight: FontWeight.w800,
            color: Color(0xFF9D1734),
          ),
        ),
      );
    }
    final isBlue = normalized.contains('blue');
    return ColoredBox(
      color: isBlue ? const Color(0xFF27A9E1) : const Color(0xFF2DD65F),
      child: Center(
        child: Icon(
          isBlue ? Icons.groups_rounded : Icons.directions_run_rounded,
          size: 28,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _JobSalaryText extends StatelessWidget {
  const _JobSalaryText({required this.job, required this.compact});

  final JobCard job;
  final bool compact;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: _amount(job),
              style: const TextStyle(
                color: Color(0xFF6155F5),
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: _unit(job.wageUnit),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0x991A1A1A),
              ),
            ),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: compact ? 13 : 16,
          height: 1,
          fontWeight: FontWeight.w400,
          color: Color(0x991A1A1A),
        ),
      ),
    ),
  );

  static String _amount(JobCard job) {
    if (job.wageAmount != null) return '${_number(job.wageAmount!)}đ';
    if (job.wageMin != null && job.wageMax != null) {
      return '${_number(job.wageMin!)} - ${_number(job.wageMax!)}đ';
    }
    if (job.wageMin != null) return 'Từ ${_number(job.wageMin!)}đ';
    if (job.wageMax != null) return 'Đến ${_number(job.wageMax!)}đ';
    return 'Thỏa thuận';
  }

  static String _number(double value) {
    final digits = value.round().toString();
    return digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  }

  static String _unit(WageUnit? unit) => switch (unit) {
    WageUnit.hour => '/giờ',
    WageUnit.session => '/buổi',
    WageUnit.day => '/ngày',
    WageUnit.month => '/tháng',
    WageUnit.task => '/việc',
    _ => '',
  };
}

class _JobLocationText extends StatelessWidget {
  const _JobLocationText({required this.job, required this.compact});

  final JobCard job;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final location = _location(job);
    if (location == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          AppIcons.location,
          size: compact ? 13 : 16,
          color: const Color(0xB31A1A1A),
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            location,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: compact ? 12 : 16,
              height: 1,
              fontWeight: FontWeight.w500,
              color: Color(0xB31A1A1A),
            ),
          ),
        ),
      ],
    );
  }

  static String? _location(JobCard job) {
    final ward = job.wardName?.trim();
    if (ward != null && ward.isNotEmpty) {
      return ward.replaceFirst(RegExp(r'^phường\s+', caseSensitive: false), '');
    }
    final province = job.provinceName?.trim();
    return province == null || province.isEmpty ? null : province;
  }
}

class _SaveJobButton extends StatelessWidget {
  const _SaveJobButton({
    required this.saved,
    required this.loading,
    required this.onTap,
    required this.compact,
  });

  final bool saved;
  final bool loading;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: compact ? 30 : 38,
    height: compact ? 30 : 38,
    child: Material(
      color: saved ? const Color(0x246155F5) : const Color(0x0D1A1A1A),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: loading ? null : onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF6155F5),
                  ),
                )
              : Icon(
                  saved ? AppIcons.savedSelected : AppIcons.saved,
                  size: compact ? 18 : 21,
                  color: saved
                      ? const Color(0xFF6155F5)
                      : const Color(0xB31A1A1A),
                ),
        ),
      ),
    ),
  );
}
