import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../jobs/presentation/widgets/job_summary_card.dart';
import '../../domain/saved_job.dart';
import '../providers/saved_jobs_provider.dart';
import '../state/saved_jobs_state.dart';

class SavedJobsPage extends ConsumerWidget {
  const SavedJobsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(savedJobsControllerProvider);
    final notifier = ref.read(savedJobsControllerProvider.notifier);
    ref.listen(savedJobsControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: const Color(0xFF6155F5),
        onRefresh: () => notifier.load(refresh: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 24, 14, 124),
              sliver: SliverList.list(
                children: [
                  const SizedBox(
                    height: 29,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Việc làm đã lưu',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 24,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SavedSearchBar(
                    onChanged: notifier.queryChanged,
                    filtered: state.filter.active,
                    onFilterTap: () => _showFilter(context, ref, state.filter),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    state.query.trim().isEmpty
                        ? '${state.total} công việc đã lưu'
                        : '${state.visibleItems.length} kết quả',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: Color(0xCC1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 13),
                  if (state.status == SavedJobsStatus.loading &&
                      state.items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF6155F5),
                        ),
                      ),
                    )
                  else if (state.status == SavedJobsStatus.failure &&
                      state.items.isEmpty)
                    _SavedJobsError(onRetry: notifier.load)
                  else if (state.visibleItems.isEmpty)
                    const _SavedJobsEmpty()
                  else
                    for (final item in state.visibleItems) ...[
                      if (item.job != null)
                        JobSummaryCard(
                          job: item.job!,
                          saving: state.removingIds.contains(item.jobId),
                          onTap: () => _openJob(context, item),
                          onSaveTap: () => _remove(context, ref, item.jobId),
                        )
                      else
                        _UnavailableSavedJobCard(
                          removing: state.removingIds.contains(item.jobId),
                          onRemove: () => _remove(context, ref, item.jobId),
                        ),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    String jobId,
  ) async {
    final removed = await ref
        .read(savedJobsControllerProvider.notifier)
        .remove(jobId);
    if (!context.mounted || !removed) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Đã bỏ lưu việc làm.')));
  }

  void _openJob(BuildContext context, SavedJob item) {
    if (item.availability == SavedJobAvailability.unavailable) return;
    context.push('/jobs/${item.jobId}');
  }

  Future<void> _showFilter(
    BuildContext context,
    WidgetRef ref,
    SavedJobsFilter initial,
  ) async {
    final result = await context.push<SavedJobsFilter>(
      '/saved-jobs/filter',
      extra: initial,
    );
    if (result == null || !context.mounted) return;
    ref.read(savedJobsControllerProvider.notifier).applyFilter(result);
  }
}

class _SavedSearchBar extends StatelessWidget {
  const _SavedSearchBar({
    required this.onChanged,
    required this.onFilterTap,
    required this.filtered,
  });

  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;
  final bool filtered;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    child: Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: onChanged,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              height: 1,
              color: Color(0xFF1A1A1A),
            ),
            decoration: InputDecoration(
              hintText: 'Tìm việc theo vị trí',
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                height: 1,
                color: Color(0x801A1A1A),
              ),
              prefixIcon: const Icon(
                AppIcons.search,
                size: 24,
                color: Color(0x991A1A1A),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Color(0x0D1A1A1A)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Color(0x0D1A1A1A)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Color(0xFF6155F5)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 50,
          height: 50,
          child: Material(
            color: filtered ? const Color(0xFFE5E1FF) : Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onFilterTap,
              customBorder: const CircleBorder(),
              child: RotatedBox(
                quarterTurns: 1,
                child: Icon(
                  AppIcons.filter,
                  size: 24,
                  color: filtered ? Color(0xFF6155F5) : Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SavedJobsEmpty extends StatelessWidget {
  const _SavedJobsEmpty();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 72),
    child: Center(
      child: Column(
        children: [
          Icon(AppIcons.saved, size: 54, color: Color(0x806155F5)),
          SizedBox(height: 12),
          Text(
            'Chưa có việc làm đã lưu',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xB31A1A1A),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SavedJobsError extends StatelessWidget {
  const _SavedJobsError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 60),
    child: Center(
      child: OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
    ),
  );
}

class _UnavailableSavedJobCard extends StatelessWidget {
  const _UnavailableSavedJobCard({
    required this.removing,
    required this.onRemove,
  });

  final bool removing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    height: 74,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x1A1A1A1A)),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Việc làm không còn khả dụng',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0x991A1A1A),
            ),
          ),
        ),
        IconButton(
          onPressed: removing ? null : onRemove,
          icon: removing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(AppIcons.savedRemove),
        ),
      ],
    ),
  );
}
