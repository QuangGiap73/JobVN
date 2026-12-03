import 'package:flutter/material.dart';

import '../../domain/application_detail.dart';
import '../../domain/my_application.dart';
import 'application_status_text.dart';

const applicationPurple = Color(0xFF6155F5);
const applicationText = Color(0xFF1A1A1A);

class ApplicationDetailHeaderCard extends StatelessWidget {
  const ApplicationDetailHeaderCard({super.key, required this.detail});
  final ApplicationDetail detail;

  @override
  Widget build(BuildContext context) => _DetailCard(
    child: Column(
      children: [
        Row(
          children: [
            _EmployerLogo(url: detail.job?.employerLogoUrl),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.job?.title ?? 'Công việc không còn khả dụng',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _figmaStyle(20, FontWeight.w600, 0xE6),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail.job?.employerName ?? 'Nhà tuyển dụng',
                    style: _figmaStyle(16, FontWeight.w500, 0xB3),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 20, color: Color(0x141A1A1A)),
        _LabelValue(label: 'Ngày ứng tuyển', value: _date(detail.submittedAt)),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: Text(
                'Trạng thái đơn',
                style: _figmaStyle(16, FontWeight.w500, 0xB3),
              ),
            ),
            ApplicationStatusText(status: detail.status, fontSize: 16),
          ],
        ),
        if (detail.attemptNo > 1) ...[
          const SizedBox(height: 9),
          _LabelValue(label: 'Lần ứng tuyển', value: 'Lần ${detail.attemptNo}'),
        ],
      ],
    ),
  );
}

class ApplicationProgress extends StatelessWidget {
  const ApplicationProgress({super.key, required this.detail});
  final ApplicationDetail detail;

  @override
  Widget build(BuildContext context) {
    final completed = detail.assessedAt != null
        ? 5
        : detail.viewedAt != null
        ? 3
        : 2;
    const steps = [
      'Gửi hồ sơ',
      'Tiếp nhận',
      'NTD xem',
      'NTD duyệt hồ sơ',
      'Phản hồi',
    ];
    return SizedBox(
      height: 52,
      child: Stack(
        children: [
          Positioned(
            top: 7,
            left: 30,
            right: 30,
            child: Row(
              children: List.generate(
                steps.length - 1,
                (index) => Expanded(
                  child: Container(
                    height: 1,
                    color: completed >= index + 2
                        ? applicationPurple
                        : const Color(0x661A1A1A),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              steps.length,
              (index) => SizedBox(
                width: 60,
                child: _ProgressStep(
                  label: steps[index],
                  active: completed >= index + 1,
                  resultStatus: index >= 3 && completed >= 5
                      ? detail.status
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ApplicationTimeline extends StatelessWidget {
  const ApplicationTimeline({super.key, required this.detail});
  final ApplicationDetail detail;

  @override
  Widget build(BuildContext context) {
    final events = <({String title, DateTime? time})>[
      (title: 'Ứng viên gửi hồ sơ thành công', time: detail.submittedAt),
      (title: 'Bộ phận tuyển dụng đã mở và xem hồ sơ', time: detail.viewedAt),
      (
        title: detail.assessedAt == null
            ? 'Nhà tuyển dụng đánh giá hồ sơ'
            : detail.status == ApplicationStatus.suitable
            ? 'Nhà tuyển dụng đánh giá hồ sơ phù hợp'
            : 'Nhà tuyển dụng đánh giá hồ sơ chưa phù hợp',
        time: detail.assessedAt,
      ),
    ];
    return _TitledCard(
      title: 'Chi tiết tiến trình ứng tuyển',
      child: Column(
        children: [
          for (var index = 0; index < events.length; index++)
            _TimelineEvent(
              event: events[index],
              isLast: index == events.length - 1,
            ),
        ],
      ),
    );
  }
}

class ApplicationIntroCard extends StatelessWidget {
  const ApplicationIntroCard({super.key, required this.intro});
  final String intro;
  @override
  Widget build(BuildContext context) => _TitledCard(
    title: 'Lời giới thiệu đã gửi',
    child: Text(intro, style: _style(13, FontWeight.w400, 0xCC)),
  );
}

class ApplicationSharedProfileCard extends StatelessWidget {
  const ApplicationSharedProfileCard({super.key, required this.snapshot});
  final ApplicationSnapshot snapshot;

  @override
  Widget build(BuildContext context) => _TitledCard(
    title: 'Hồ sơ đã chia sẻ',
    child: Column(
      children: [
        _ProfileRow(label: 'Họ tên', value: snapshot.fullName),
        _ProfileRow(label: 'Số điện thoại', value: snapshot.phone),
        if (snapshot.skills.isNotEmpty)
          _ProfileRow(label: 'Kỹ năng', value: snapshot.skills.first),
        if (snapshot.experiences.isNotEmpty)
          _ProfileRow(
            label: 'Kinh nghiệm',
            value: '${snapshot.experiences.length} mục',
          ),
        if (snapshot.educations.isNotEmpty)
          _ProfileRow(
            label: 'Học vấn',
            value: '${snapshot.educations.length} mục',
          ),
        if (snapshot.availability.isNotEmpty)
          _ProfileRow(
            label: 'Lịch rảnh',
            value: _availability(snapshot.availability),
            last: true,
          ),
      ],
    ),
  );
}

class ApplicationCvCard extends StatelessWidget {
  const ApplicationCvCard({super.key, required this.cv});
  final ApplicationCv cv;
  @override
  Widget build(BuildContext context) => _TitledCard(
    title: 'CV đã gửi',
    child: Row(
      children: [
        const Icon(Icons.description_outlined, color: applicationPurple),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cv.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _style(13, FontWeight.w500),
              ),
              const SizedBox(height: 3),
              Text(
                _fileSize(cv.sizeBytes),
                style: _style(12, FontWeight.w400, 0x99),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ApplicationJobInformationCard extends StatelessWidget {
  const ApplicationJobInformationCard({
    super.key,
    required this.detail,
    required this.onOpenJob,
  });
  final ApplicationDetail detail;
  final VoidCallback? onOpenJob;

  @override
  Widget build(BuildContext context) => _TitledCard(
    title: 'Thông tin công việc',
    child: Column(
      children: [
        _ProfileRow(
          label: 'Đơn vị tuyển dụng',
          value: detail.job?.employerName ?? 'Không còn khả dụng',
        ),
        if (detail.job != null)
          _ProfileRow(label: 'Địa điểm', value: _location(detail.job!)),
        if (onOpenJob != null)
          InkWell(
            onTap: onOpenJob,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chi tiết tuyển dụng',
                      style: _figmaStyle(16, FontWeight.w500, 0xB3),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: Color(0xFF1A1A1A),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: _decoration(),
    child: child,
  );
}

class _TitledCard extends StatelessWidget {
  const _TitledCard({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => _DetailCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            height: 24 / 18,
            letterSpacing: 0,
            fontWeight: FontWeight.w600,
            color: applicationText,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: _figmaStyle(16, FontWeight.w500, 0xB3)),
      ),
      Text(value, style: _figmaStyle(16, FontWeight.w500)),
    ],
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.label,
    required this.value,
    this.last = false,
  });
  final String label;
  final String value;
  final bool last;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: Color(0x141A1A1A))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: _figmaStyle(16, FontWeight.w500, 0xB3)),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: _figmaStyle(16, FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.label,
    required this.active,
    this.resultStatus,
  });
  final String label;
  final bool active;
  final ApplicationStatus? resultStatus;
  @override
  Widget build(BuildContext context) {
    final color = resultStatus == null
        ? (active ? applicationPurple : const Color(0x331A1A1A))
        : ApplicationStatusText.color(resultStatus!);
    return Column(
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: active ? color : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1),
          ),
          child: active
              ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          style: _figmaStyle(12, FontWeight.w500, 0xB3),
        ),
      ],
    );
  }
}

class _TimelineEvent extends StatelessWidget {
  const _TimelineEvent({required this.event, required this.isLast});
  final ({String title, DateTime? time}) event;
  final bool isLast;
  @override
  Widget build(BuildContext context) {
    final completed = event.time != null;
    final color = completed ? applicationPurple : const Color(0x991A1A1A);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 15,
            child: Column(
              children: [
                Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: completed ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color),
                  ),
                  child: completed
                      ? const Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: Colors.white,
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: completed
                          ? const Color(0x806155F5)
                          : const Color(0x331A1A1A),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: _figmaStyle(16, FontWeight.w500)),
                  const SizedBox(height: 6),
                  if (event.time != null)
                    Row(
                      children: [
                        Text(
                          _date(event.time!),
                          style: _figmaStyle(14, FontWeight.w500, 0x99),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _time(event.time!),
                          style: _figmaStyle(14, FontWeight.w500, 0x99),
                        ),
                      ],
                    )
                  else
                    Text(
                      'Đang chờ',
                      style: _figmaStyle(14, FontWeight.w500, 0x80),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployerLogo extends StatelessWidget {
  const _EmployerLogo({this.url});
  final String? url;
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
    child: url?.isNotEmpty == true
        ? Image.network(
            url!,
            fit: BoxFit.cover,
            cacheWidth: 144,
            errorBuilder: (_, _, _) => const Icon(Icons.business_outlined),
          )
        : const Icon(Icons.business_outlined),
  );
}

BoxDecoration _decoration() => BoxDecoration(
  color: Colors.white.withValues(alpha: .88),
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: const Color(0x141A1A1A)),
);
TextStyle _style(double size, FontWeight weight, [int alpha = 0xFF]) =>
    TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      height: 1.25,
      fontWeight: weight,
      color: applicationText.withAlpha(alpha),
    );

TextStyle _figmaStyle(double size, FontWeight weight, [int alpha = 0xFF]) =>
    TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      height: 1,
      letterSpacing: 0,
      fontWeight: weight,
      color: applicationText.withAlpha(alpha),
    );
String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
String _location(ApplicationDetailJob job) {
  String clean(String value) => value.replaceFirst(
    RegExp(r'^(phường|xã|thị trấn|thành phố|tỉnh)\s+', caseSensitive: false),
    '',
  );
  return [
    job.wardName,
    job.provinceName,
  ].whereType<String>().map(clean).where((item) => item.isNotEmpty).join(', ');
}

String _availability(List<Map<String, dynamic>> values) {
  const days = {
    'MON': 'T2',
    'TUE': 'T3',
    'WED': 'T4',
    'THU': 'T5',
    'FRI': 'T6',
    'SAT': 'T7',
    'SUN': 'CN',
  };
  return values.map((item) => days[item['day']] ?? '${item['day']}').join(', ');
}

String _fileSize(int bytes) => bytes >= 1024 * 1024
    ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
    : '${(bytes / 1024).ceil()} KB';
