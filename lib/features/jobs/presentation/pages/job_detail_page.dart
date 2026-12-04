import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../shared/widgets/app_tab_background.dart';
import '../../../applications/presentation/widgets/application_success_dialog.dart';
import '../../../saved_jobs/presentation/providers/saved_jobs_provider.dart';
import '../../domain/job_detail.dart';
import '../providers/job_detail_provider.dart';
import '../widgets/job_detail_widgets.dart';

class JobDetailPage extends ConsumerStatefulWidget {
  const JobDetailPage({super.key, required this.jobId});
  final String jobId;

  @override
  ConsumerState<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends ConsumerState<JobDetailPage> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(jobDetailProvider(widget.jobId));
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _DetailHeader(),
              Expanded(
                child: detail.when(
                  loading: () => const _DetailLoading(),
                  error: (_, _) => _DetailError(
                    onRetry: () =>
                        ref.invalidate(jobDetailProvider(widget.jobId)),
                  ),
                  data: (job) => _DetailContent(job: job),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: switch (detail.value) {
        final JobDetail job => _DetailBottomBar(
          job: job,
          saving: _saving,
          onSave: () => _toggleSave(job),
          onApply: () => _apply(job),
        ),
        _ => null,
      },
    );
  }

  Future<void> _toggleSave(JobDetail job) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final repository = ref.read(savedJobsRepositoryProvider);
      if (job.viewer?.saved == true) {
        await repository.remove(job.id);
      } else {
        await repository.save(job.id);
      }
      ref.invalidate(jobDetailProvider(widget.jobId));
      ref.invalidate(savedJobsControllerProvider);
      if (mounted) {
        _message(
          job.viewer?.saved == true
              ? 'Đã bỏ lưu việc làm.'
              : 'Đã lưu việc làm.',
        );
      }
    } catch (_) {
      if (mounted) _message('Không thể cập nhật việc làm đã lưu.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _apply(JobDetail job) async {
    final canApply = job.acceptingApplications && job.viewer?.canApply != false;
    if (canApply) {
      final action = await context.push<ApplySuccessAction>(
        '/jobs/${job.id}/apply',
      );
      if (action == ApplySuccessAction.viewApplication && mounted) {
        _message('Màn chi tiết đơn ứng tuyển sẽ được triển khai tiếp.');
      }
      return;
    }
    if (job.viewer?.latestApplicationId != null) {
      _message('Màn chi tiết đơn ứng tuyển sẽ được triển khai tiếp.');
    } else {
      _message(switch (job.viewer?.blocker) {
        'ALREADY_APPLIED' => 'Bạn đã ứng tuyển công việc này.',
        'ATTEMPTS_EXHAUSTED' => 'Bạn đã hết lượt ứng tuyển công việc này.',
        _ => 'Công việc hiện không còn nhận hồ sơ.',
      });
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.job});
  final JobDetail job;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    cacheExtent: 800,
    physics: const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 112),
        sliver: SliverList.list(
          children: [
            RepaintBoundary(child: JobDetailOverview(job: job)),
            if (job.imageUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              _JobImages(urls: job.imageUrls),
            ],
            const SizedBox(height: 12),
            JobTextSection(title: 'Mô tả công việc', content: job.description),
            const SizedBox(height: 12),
            JobTextSection(
              title: 'Yêu cầu ứng viên',
              content: job.requirements,
            ),
            const SizedBox(height: 12),
            JobTextSection(title: 'Quyền lợi', content: job.benefits),
            const SizedBox(height: 12),
            JobLocationSection(job: job),
            const SizedBox(height: 12),
            JobScheduleSection(job: job),
            const SizedBox(height: 12),
            JobGeneralInformation(job: job),
            const SizedBox(height: 12),
            JobEmployerSection(
              job: job,
              onTap: () {
                if (job.employer.id.isEmpty) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Không tìm thấy thông tin nhà tuyển dụng.',
                        ),
                      ),
                    );
                  return;
                }
                context.push('/employers/${job.employer.id}');
              },
            ),
          ],
        ),
      ),
    ],
  );
}

class _JobImages extends StatefulWidget {
  const _JobImages({required this.urls});
  final List<String> urls;
  @override
  State<_JobImages> createState() => _JobImagesState();
}

class _JobImagesState extends State<_JobImages> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 174,
    child: Stack(
      children: [
        PageView.builder(
          itemCount: widget.urls.length,
          onPageChanged: (value) => setState(() => _index = value),
          itemBuilder: (_, index) => ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              widget.urls[index],
              fit: BoxFit.cover,
              width: double.infinity,
              cacheWidth:
                  (MediaQuery.sizeOf(context).width *
                          MediaQuery.devicePixelRatioOf(context))
                      .round(),
              frameBuilder: (_, child, frame, _) => AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 180),
                child: child,
              ),
              errorBuilder: (_, _, _) => const ColoredBox(
                color: Color(0x0D1A1A1A),
                child: Center(child: Icon(Icons.image_not_supported_outlined)),
              ),
            ),
          ),
        ),
        if (widget.urls.length > 1)
          Positioned(
            right: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_index + 1}/${widget.urls.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
      ],
    ),
  );
}

class _DetailBottomBar extends StatelessWidget {
  const _DetailBottomBar({
    required this.job,
    required this.saving,
    required this.onSave,
    required this.onApply,
  });
  final JobDetail job;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final hasApplication = job.viewer?.latestApplicationId != null;
    final enabled = job.acceptingApplications && job.viewer?.canApply != false;
    return SafeArea(
      top: false,
      child: Container(
        height: 74,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: Color(0xFFF9F9FC),
          border: Border(top: BorderSide(color: Color(0x141A1A1A))),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: OutlinedButton(
                onPressed: saving ? null : onSave,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                  side: const BorderSide(color: detailPurple),
                ),
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        job.viewer?.saved == true
                            ? AppIcons.savedSelected
                            : AppIcons.saved,
                        color: detailPurple,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: enabled || hasApplication ? onApply : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: detailPurple,
                    disabledBackgroundColor: const Color(0x4D6155F5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    enabled
                        ? (hasApplication ? 'Ứng tuyển lại' : 'Ứng tuyển ngay')
                        : hasApplication
                        ? 'Xem đơn ứng tuyển'
                        : 'Đã ngừng nhận hồ sơ',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 14, 16, 10),
    child: Row(
      children: [
        SizedBox(
          width: 20,
          height: 34,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(10),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Icon(Icons.chevron_left_rounded, size: 28),
            ),
          ),
        ),
        const SizedBox(width: 1),
        const Text(
          'Chi tiết công việc',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: detailText,
          ),
        ),
      ],
    ),
  );
}

class _DetailLoading extends StatelessWidget {
  const _DetailLoading();
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: detailPurple));
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Không thể tải chi tiết công việc.'),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    ),
  );
}
