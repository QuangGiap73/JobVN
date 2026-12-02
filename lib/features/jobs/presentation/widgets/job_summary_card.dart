import 'package:flutter/material.dart';

import '../../../home/domain/home_models.dart';

class JobSummaryCard extends StatelessWidget {
  const JobSummaryCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onSaveTap,
    this.saving = false,
  });

  final JobCard job;
  final VoidCallback onTap;
  final VoidCallback onSaveTap;
  final bool saving;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0x1A1A1A1A)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _JobLogo(job: job),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          height: 19 / 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        height: 17,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _employerName(job),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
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
                const SizedBox(width: 10),
                _SaveJobButton(
                  saved: job.saved == true,
                  loading: saving,
                  onTap: onSaveTap,
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 19,
              child: Row(
                children: [
                  Expanded(flex: 4, child: _JobSalaryText(job: job)),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _JobLocationText(job: job),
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
  const _JobLogo({required this.job});

  final JobCard job;

  @override
  Widget build(BuildContext context) {
    final url = job.employer.logoUrl;
    return Container(
      width: 48,
      height: 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
  const _JobSalaryText({required this.job});

  final JobCard job;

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
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(text: _unit(job.wageUnit)),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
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
      return '${_number(job.wageMin!)}–${_number(job.wageMax!)}đ';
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
  const _JobLocationText({required this.job});

  final JobCard job;

  @override
  Widget build(BuildContext context) {
    final location = _location(job);
    if (location == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 16,
          color: Color(0xB31A1A1A),
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            location,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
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
  });

  final bool saved;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 38,
    height: 38,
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
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 21,
                  color: saved
                      ? const Color(0xFF6155F5)
                      : const Color(0xB31A1A1A),
                ),
        ),
      ),
    ),
  );
}
