import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../domain/application_detail.dart';
import '../providers/application_detail_provider.dart';
import '../widgets/application_detail_widgets.dart';

class ApplicationDetailPage extends ConsumerWidget {
  const ApplicationDetailPage({super.key, required this.applicationId});
  final String applicationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(applicationDetailProvider(applicationId));
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          bottom: false,
          child: detail.when(
            skipLoadingOnRefresh: false,
            skipLoadingOnReload: false,
            loading: () => const Center(
              child: CircularProgressIndicator(color: applicationPurple),
            ),
            error: (error, _) => _DetailError(
              message: error.toString(),
              onRetry: () async {
                final _ = await ref.refresh(
                  applicationDetailProvider(applicationId).future,
                );
              },
            ),
            data: (data) => _DetailBody(detail: data),
          ),
        ),
      ),
      bottomNavigationBar: switch (detail.value) {
        final ApplicationDetail data when data.editable || data.canReapply =>
          _ApplicationActionBar(detail: data),
        _ => null,
      },
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.detail});
  final ApplicationDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RefreshIndicator(
    color: applicationPurple,
    onRefresh: () => ref.refresh(applicationDetailProvider(detail.id).future),
    child: CustomScrollView(
      cacheExtent: 700,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            10,
            14,
            10,
            detail.editable || detail.canReapply ? 100 : 30,
          ),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 34,
                    child: InkWell(
                      onTap: context.pop,
                      borderRadius: BorderRadius.circular(10),
                      child: const Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(Icons.chevron_left_rounded, size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 1),
                  const Text(
                    'Chi tiết ứng tuyển',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 24,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: applicationText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              RepaintBoundary(
                child: ApplicationDetailHeaderCard(detail: detail),
              ),
              const SizedBox(height: 14),
              ApplicationProgress(detail: detail),
              const SizedBox(height: 14),
              RepaintBoundary(child: ApplicationTimeline(detail: detail)),
              if (detail.snapshot.intro?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 12),
                RepaintBoundary(
                  child: ApplicationIntroCard(
                    intro: detail.snapshot.intro!.trim(),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              RepaintBoundary(
                child: ApplicationSharedProfileCard(snapshot: detail.snapshot),
              ),
              if (detail.cv != null) ...[
                const SizedBox(height: 12),
                RepaintBoundary(child: ApplicationCvCard(cv: detail.cv!)),
              ],
              const SizedBox(height: 12),
              RepaintBoundary(
                child: ApplicationJobInformationCard(
                  detail: detail,
                  onOpenJob: detail.job == null
                      ? null
                      : () => context.push('/jobs/${detail.jobId}'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ApplicationActionBar extends StatelessWidget {
  const _ApplicationActionBar({required this.detail});
  final ApplicationDetail detail;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      height: 72,
      padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
      decoration: const BoxDecoration(
        color: Color(0xFFF9F9FC),
        border: Border(top: BorderSide(color: Color(0x141A1A1A))),
      ),
      child: FilledButton(
        onPressed: () => detail.editable
            ? context.push('/applications/${detail.id}/edit')
            : context.push('/jobs/${detail.jobId}/apply'),
        style: FilledButton.styleFrom(
          backgroundColor: applicationPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          detail.editable
              ? 'Chỉnh sửa đơn ứng tuyển'
              : 'Ứng tuyển lại (${detail.remainingAttempts} lượt còn lại)',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});
  final String message;
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Không thể tải chi tiết đơn ứng tuyển.'),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xB31A1A1A),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () async => onRetry(),
          child: const Text('Thử lại'),
        ),
      ],
    ),
  );
}
