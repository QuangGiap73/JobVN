import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../home/domain/home_models.dart';
import '../../domain/public_employer.dart';
import '../state/public_employer_state.dart';

const employerPurple = Color(0xFF6155F5);
const employerText = Color(0xFF1A1A1A);

class EmployerProfileHeader extends StatelessWidget {
  const EmployerProfileHeader({
    super.key,
    required this.employer,
    required this.isFollowing,
    required this.loading,
    required this.onFollow,
    required this.onReport,
  });

  final PublicEmployer employer;
  final bool isFollowing;
  final bool loading;
  final VoidCallback onFollow;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          _EmployerAvatar(logoUrl: employer.logoUrl, size: 52),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        employer.displayName ?? 'Nhà tuyển dụng',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: employerText,
                        ),
                      ),
                    ),
                    if (employer.emailVerified) ...[
                      const SizedBox(width: 5),
                      const Icon(
                        AppIcons.verified,
                        size: 15,
                        color: employerPurple,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  employer.website ?? employer.area ?? 'Chưa cập nhật website',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    height: 1.2,
                    color: Color(0xB31A1A1A),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onReport,
            visualDensity: VisualDensity.compact,
            icon: const Icon(AppIcons.flag, size: 21),
          ),
        ],
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        height: 38,
        child: FilledButton.icon(
          onPressed: loading ? null : onFollow,
          icon: loading
              ? const SizedBox.square(
                  dimension: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(
                  isFollowing ? Icons.check_rounded : AppIcons.follow,
                  size: 16,
                ),
          label: Text(isFollowing ? 'Đang theo dõi' : 'Theo dõi'),
          style: FilledButton.styleFrom(
            backgroundColor: employerPurple,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0x996155F5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    ],
  );
}

class EmployerFigmaAboutSection extends StatefulWidget {
  const EmployerFigmaAboutSection({super.key, required this.employer});

  final PublicEmployer employer;

  @override
  State<EmployerFigmaAboutSection> createState() =>
      _EmployerFigmaAboutSectionState();
}

class _EmployerFigmaAboutSectionState extends State<EmployerFigmaAboutSection> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final employer = widget.employer;
    final bio = employer.bio ?? 'Nhà tuyển dụng chưa cập nhật giới thiệu.';
    final type = _employerTypeLabel(employer.employerType) ?? 'Chưa cập nhật';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _EmployerSectionTitle('Giới thiệu công ty / cá nhân'),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: _figmaCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bio,
                maxLines: expanded ? null : 3,
                overflow: expanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  height: 1.25,
                  color: Color(0xCC1A1A1A),
                ),
              ),
              if (bio.length > 100)
                GestureDetector(
                  onTap: () => setState(() => expanded = !expanded),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      expanded ? 'Thu gọn' : 'Xem thêm',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: employerPurple,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        const _EmployerSectionTitle('Thông tin chung'),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _figmaCardDecoration(),
          child: Column(
            children: [
              _EmployerInfoLine(
                icon: AppIcons.employerType,
                label: 'Loại chủ thể',
                value: type,
              ),
              const Divider(height: 1, color: Color(0x141A1A1A)),
              _EmployerInfoLine(
                icon: AppIcons.location,
                label: 'Địa chỉ',
                value: employer.area ?? 'Chưa cập nhật',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class EmployerCompactJobCard extends StatelessWidget {
  const EmployerCompactJobCard({
    super.key,
    required this.job,
    required this.saving,
    required this.onTap,
    required this.onSave,
  });

  final JobCard job;
  final bool saving;
  final VoidCallback onTap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .92),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 88,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x141A1A1A)),
        ),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _JobLogo(job: job),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          job.employer.displayName ?? 'Nhà tuyển dụng',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Color(0x991A1A1A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: saving ? null : onSave,
                      icon: saving
                          ? const SizedBox.square(
                              dimension: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              job.saved == true
                                  ? AppIcons.savedSelected
                                  : AppIcons.saved,
                              size: 18,
                              color: job.saved == true
                                  ? employerPurple
                                  : const Color(0xB31A1A1A),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text.rich(
                  TextSpan(
                    text: _compactWage(job),
                    children: [
                      TextSpan(
                        text: _compactUnit(job.wageUnit),
                        style: const TextStyle(color: Color(0x991A1A1A)),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: employerPurple,
                  ),
                ),
                const Spacer(),
                const Icon(
                  AppIcons.location,
                  size: 13,
                  color: Color(0x991A1A1A),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    job.wardName ?? job.provinceName ?? 'Chưa cập nhật',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0x991A1A1A),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmployerSectionTitle extends StatelessWidget {
  const _EmployerSectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Inter',
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: employerText,
    ),
  );
}

class _EmployerInfoLine extends StatelessWidget {
  const _EmployerInfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0x991A1A1A)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: Color(0x991A1A1A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  height: 1.2,
                  color: employerText,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _JobLogo extends StatelessWidget {
  const _JobLogo({required this.job});
  final JobCard job;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0x141A1A1A)),
    ),
    child: job.employer.logoUrl?.isNotEmpty == true
        ? Image.network(
            job.employer.logoUrl!,
            fit: BoxFit.contain,
            cacheWidth: 100,
          )
        : const Icon(Icons.business_outlined, size: 20, color: employerPurple),
  );
}

BoxDecoration _figmaCardDecoration() => BoxDecoration(
  color: Colors.white.withValues(alpha: .70),
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: const Color(0x1A1A1A1A)),
);

String _compactWage(JobCard job) {
  String money(double value) => value.round().toString().replaceAllMapped(
    RegExp(r'(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  if (job.wageAmount != null) return '${money(job.wageAmount!)}đ';
  if (job.wageMin != null && job.wageMax != null) {
    return '${money(job.wageMin!)}–${money(job.wageMax!)}đ';
  }
  if (job.wageMin != null) return 'Từ ${money(job.wageMin!)}đ';
  if (job.wageMax != null) return 'Đến ${money(job.wageMax!)}đ';
  return 'Thỏa thuận';
}

String _compactUnit(WageUnit? unit) => switch (unit) {
  WageUnit.hour => '/giờ',
  WageUnit.session => '/buổi',
  WageUnit.day => '/ngày',
  WageUnit.month => '/tháng',
  WageUnit.task => '/việc',
  _ => '',
};

class EmployerOverviewCard extends StatelessWidget {
  const EmployerOverviewCard({
    super.key,
    required this.employer,
    required this.isFollowing,
    required this.notifyNewJobs,
    required this.mutatingFollow,
    required this.onToggleFollow,
    required this.onToggleNotify,
  });

  final PublicEmployer employer;
  final bool isFollowing;
  final bool notifyNewJobs;
  final bool mutatingFollow;
  final VoidCallback onToggleFollow;
  final VoidCallback onToggleNotify;

  @override
  Widget build(BuildContext context) {
    final typeLabel = _employerTypeLabel(employer.employerType);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EmployerAvatar(logoUrl: employer.logoUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employer.displayName ?? 'Nhà tuyển dụng',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: employerText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (typeLabel != null)
                          _BadgeChip(
                            label: '$typeLabel (tự khai)',
                            background: const Color(0x186155F5),
                            foreground: employerPurple,
                          ),
                        _BadgeChip(
                          icon: employer.emailVerified
                              ? Icons.verified_outlined
                              : Icons.info_outline_rounded,
                          label: employer.emailVerified
                              ? 'Email đã xác minh'
                              : 'Chưa xác minh email',
                          background: employer.emailVerified
                              ? const Color(0x1A1E9E52)
                              : const Color(0x121A1A1A),
                          foreground: employer.emailVerified
                              ? const Color(0xFF188645)
                              : const Color(0x991A1A1A),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (employer.area != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  AppIcons.location,
                  size: 16,
                  color: Color(0xB31A1A1A),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    employer.area!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xB31A1A1A),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: isFollowing
                      ? OutlinedButton.icon(
                          onPressed: mutatingFollow ? null : onToggleFollow,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Đang theo dõi'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: employerPurple,
                            side: const BorderSide(color: employerPurple),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : FilledButton.icon(
                          onPressed: mutatingFollow ? null : onToggleFollow,
                          icon: mutatingFollow
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.add_rounded, size: 20),
                          label: const Text('Theo dõi'),
                          style: FilledButton.styleFrom(
                            backgroundColor: employerPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),
              ),
              if (isFollowing) ...[
                const SizedBox(width: 10),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: mutatingFollow ? null : onToggleNotify,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: notifyNewJobs
                          ? employerPurple
                          : const Color(0x991A1A1A),
                      side: BorderSide(
                        color: notifyNewJobs
                            ? employerPurple
                            : const Color(0x331A1A1A),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Icon(
                      notifyNewJobs
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class EmployerMetricsCard extends StatelessWidget {
  const EmployerMetricsCard({super.key, required this.employer});
  final PublicEmployer employer;

  @override
  Widget build(BuildContext context) {
    final viewRateText = employer.profileViewRate == null
        ? 'Chưa đủ dữ liệu'
        : '${employer.profileViewRate}%';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: _cardDecoration(),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _MetricColumn(
                label: 'Tin đã duyệt',
                value: '${employer.approvedJobCount}',
              ),
            ),
            const VerticalDivider(
              width: 12,
              thickness: 1,
              color: Color(0x141A1A1A),
            ),
            Expanded(
              child: _MetricColumn(
                label: 'Tỷ lệ xem hồ sơ',
                value: viewRateText,
                highlight: employer.profileViewRate != null,
              ),
            ),
            const VerticalDivider(
              width: 12,
              thickness: 1,
              color: Color(0x141A1A1A),
            ),
            Expanded(
              child: _MetricColumn(
                label: 'Tham gia',
                value: _formatDate(employer.joinedAt),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class EmployerTabBar extends StatelessWidget {
  const EmployerTabBar({
    super.key,
    required this.activeTab,
    required this.jobsTotal,
    required this.onChanged,
  });

  final PublicEmployerTab activeTab;
  final int jobsTotal;
  final ValueChanged<PublicEmployerTab> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .78),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x141A1A1A)),
    ),
    child: Row(
      children: [
        Expanded(
          child: _TabPill(
            label: 'Giới thiệu',
            selected: activeTab == PublicEmployerTab.about,
            onTap: () => onChanged(PublicEmployerTab.about),
          ),
        ),
        Expanded(
          child: _TabPill(
            label: 'Tuyển dụng ($jobsTotal)',
            selected: activeTab == PublicEmployerTab.jobs,
            onTap: () => onChanged(PublicEmployerTab.jobs),
          ),
        ),
      ],
    ),
  );
}

class EmployerAboutSection extends StatelessWidget {
  const EmployerAboutSection({
    super.key,
    required this.employer,
    required this.onWebsiteTap,
  });

  final PublicEmployer employer;
  final ValueChanged<String> onWebsiteTap;

  @override
  Widget build(BuildContext context) {
    final typeLabel = _employerTypeLabel(employer.employerType);
    final infoRows = <Widget>[
      if (typeLabel != null)
        _InfoRow(
          icon: Icons.badge_outlined,
          label: 'Loại chủ thể',
          value: '$typeLabel (tự khai)',
        ),
      if (employer.industry != null)
        _InfoRow(
          icon: Icons.category_outlined,
          label: 'Lĩnh vực hoạt động',
          value: employer.industry!,
        ),
      if (employer.companySize != null)
        _InfoRow(
          icon: Icons.groups_outlined,
          label: 'Quy mô nhân sự',
          value: employer.companySize!,
        ),
      if (employer.area != null)
        _InfoRow(
          icon: AppIcons.location,
          label: 'Khu vực hoạt động',
          value: employer.area!,
        ),
      if (employer.website != null)
        _InfoRow(
          icon: Icons.language_rounded,
          label: 'Website',
          value: employer.website!,
          onTap: () => onWebsiteTap(employer.website!),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Giới thiệu chung',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: employerText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Text(
            employer.bio ?? 'Nhà tuyển dụng chưa cập nhật mô tả giới thiệu.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.45,
              color: employer.bio == null
                  ? const Color(0x801A1A1A)
                  : const Color(0xCC1A1A1A),
            ),
          ),
        ),
        if (infoRows.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Thông tin chi tiết',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: employerText,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                for (var i = 0; i < infoRows.length; i++) ...[
                  infoRows[i],
                  if (i != infoRows.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x141A1A1A)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 17,
                color: Color(0x991A1A1A),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Thông tin loại chủ thể do nhà tuyển dụng tự khai. Trạng thái xác minh chỉ áp dụng cho email đăng nhập, không phải xác minh pháp nhân.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    height: 1.35,
                    color: Color(0x991A1A1A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmployerAvatar extends StatelessWidget {
  const _EmployerAvatar({this.logoUrl, this.size = 60});
  final String? logoUrl;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x141A1A1A)),
    ),
    child: logoUrl?.isNotEmpty == true
        ? Image.network(
            logoUrl!,
            fit: BoxFit.cover,
            cacheWidth: 180,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.business_outlined, color: employerPurple),
          )
        : const Icon(Icons.business_outlined, color: employerPurple, size: 28),
  );
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: foreground,
          ),
        ),
      ],
    ),
  );
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    this.highlight = true,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: highlight ? employerPurple : employerText,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          height: 1.2,
          color: Color(0x991A1A1A),
        ),
      ),
    ],
  );
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? employerPurple : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : const Color(0xB31A1A1A),
        ),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: const Color(0x991A1A1A)),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: Color(0x991A1A1A),
              ),
            ),
            const SizedBox(height: 2),
            GestureDetector(
              onTap: onTap,
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: onTap != null ? employerPurple : employerText,
                  decoration: onTap != null
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: employerPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white.withValues(alpha: .88),
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: const Color(0x141A1A1A)),
);

String? _employerTypeLabel(EmployerKind? kind) => switch (kind) {
  EmployerKind.individual => 'Cá nhân',
  EmployerKind.householdBusiness => 'Hộ kinh doanh',
  EmployerKind.company => 'Công ty',
  EmployerKind.organization => 'Tổ chức',
  EmployerKind.unknown || null => null,
};
