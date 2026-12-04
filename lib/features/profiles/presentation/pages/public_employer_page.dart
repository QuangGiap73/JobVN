import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../../shared/widgets/app_tab_background.dart';
import '../../../jobs/presentation/widgets/job_summary_card.dart';
import '../providers/public_employer_provider.dart';
import '../state/public_employer_state.dart';
import '../widgets/public_employer_widgets.dart';

class PublicEmployerPage extends ConsumerWidget {
  const PublicEmployerPage({super.key, required this.employerId});
  final String employerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(publicEmployerControllerProvider(employerId));
    final controller = ref.read(
      publicEmployerControllerProvider(employerId).notifier,
    );

    ref.listen<PublicEmployerState>(
      publicEmployerControllerProvider(employerId),
      (previous, next) {
        final message = next.actionMessage;
        if (message != null && message != previous?.actionMessage) {
          _showMessage(context, message);
        }
      },
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: AppTabBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _EmployerPageHeader(),
              Expanded(
                child: switch (state.status) {
                  PublicEmployerStatus.loading when state.employer == null =>
                    const Center(
                      child: CircularProgressIndicator(color: employerPurple),
                    ),
                  PublicEmployerStatus.failure when state.employer == null =>
                    _EmployerErrorView(
                      message:
                          state.errorMessage ??
                          'Không thể tải thông tin nhà tuyển dụng.',
                      onRetry: controller.load,
                    ),
                  _ => RefreshIndicator(
                    color: employerPurple,
                    onRefresh: () => controller.load(refresh: true),
                    child: CustomScrollView(
                      cacheExtent: 800,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 116),
                          sliver: SliverList.list(
                            children: [
                              RepaintBoundary(
                                child: EmployerProfileHeader(
                                  employer: state.employer!,
                                  isFollowing: state.isFollowing,
                                  loading: state.mutatingFollow,
                                  onFollow: controller.toggleFollow,
                                  onReport: () => _showMessage(
                                    context,
                                    'Chức năng báo cáo nhà tuyển dụng sẽ được triển khai tiếp.',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 13),
                              RepaintBoundary(
                                child: EmployerFigmaAboutSection(
                                  employer: state.employer!,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Tin tuyển dụng (${state.jobsTotal})',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: employerText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._jobsList(context, state, controller),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 4,
        onTap: (index) {
          if (index == 2) {
            context.push('/jobs/map');
          } else {
            context.go('/home?tab=$index');
          }
        },
      ),
    );
  }

  List<Widget> _jobsList(
    BuildContext context,
    PublicEmployerState state,
    PublicEmployerController controller,
  ) {
    if (state.jobs.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .88),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x141A1A1A)),
          ),
          child: const Column(
            children: [
              Icon(Icons.work_off_outlined, size: 36, color: Color(0x661A1A1A)),
              SizedBox(height: 8),
              Text(
                'Hiện chưa có tin tuyển dụng nào đang mở.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: Color(0x991A1A1A),
                ),
              ),
            ],
          ),
        ),
      ];
    }

    return [
      for (final job in state.jobs) ...[
        RepaintBoundary(
          child: JobSummaryCard(
            job: job,
            saving: state.savingJobIds.contains(job.id),
            compact: true,
            onTap: () => context.push('/jobs/${job.id}'),
            onSaveTap: () => controller.toggleSavedJob(job),
          ),
        ),
        const SizedBox(height: 8),
      ],
      if (state.hasMoreJobs) ...[
        const SizedBox(height: 4),
        SizedBox(
          height: 44,
          child: OutlinedButton(
            onPressed: state.loadingMoreJobs ? null : controller.loadMoreJobs,
            style: OutlinedButton.styleFrom(
              foregroundColor: employerPurple,
              side: const BorderSide(color: employerPurple),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: state.loadingMoreJobs
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: employerPurple,
                    ),
                  )
                : const Text('Xem thêm việc làm'),
          ),
        ),
      ],
    ];
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EmployerPageHeader extends StatelessWidget {
  const _EmployerPageHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            InkWell(
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home?tab=4');
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: const SizedBox(
                width: 28,
                height: 40,
                child: Icon(AppIcons.arrowLeft, size: 25, color: employerText),
              ),
            ),
            const SizedBox(width: 2),
            const Expanded(
              child: Text(
                'Chi tiết nhà tuyển dụng',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: employerText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmployerErrorView extends StatelessWidget {
  const _EmployerErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              color: employerText,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}
