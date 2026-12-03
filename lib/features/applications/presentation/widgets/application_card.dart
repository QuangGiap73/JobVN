import 'package:flutter/material.dart';

import '../../domain/my_application.dart';
import 'application_status_text.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.onTap,
  });
  final MyApplication application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final job = application.job;
    return Material(
      color: Colors.white.withValues(alpha: .9),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x141A1A1A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ApplicationLogo(url: job?.employerLogoUrl),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job?.title ?? 'Công việc không còn khả dụng',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 18,
                            height: 1.12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          job?.employerName ?? 'Nhà tuyển dụng',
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
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 30,
                    color: Color(0xCC1A1A1A),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: Color(0x991A1A1A),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Nộp ${_date(application.submittedAt)}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: Color(0xB31A1A1A),
                    ),
                  ),
                  if (application.attemptNo > 1) ...[
                    const SizedBox(width: 8),
                    Text(
                      '• Lần ${application.attemptNo}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0x991A1A1A),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              ApplicationStatusText(status: application.status),
            ],
          ),
        ),
      ),
    );
  }

  static String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _ApplicationLogo extends StatelessWidget {
  const _ApplicationLogo({this.url});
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
    child: url == null || url!.trim().isEmpty
        ? const Icon(Icons.business_outlined, color: Color(0x991A1A1A))
        : Image.network(
            url!,
            fit: BoxFit.cover,
            cacheWidth: 144,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.business_outlined, color: Color(0x991A1A1A)),
          ),
  );
}
