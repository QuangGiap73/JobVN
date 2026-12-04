import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../shared/widgets/app_tab_background.dart';
import '../../../jobs/presentation/widgets/job_summary_card.dart';
import '../providers/job_search_provider.dart';
import '../state/job_search_state.dart';
import '../widgets/search_location_sheet.dart';

class JobSearchPage extends ConsumerStatefulWidget {
  const JobSearchPage({super.key});

  @override
  ConsumerState<JobSearchPage> createState() => _JobSearchPageState();
}

class _JobSearchPageState extends ConsumerState<JobSearchPage> {
  late final TextEditingController queryController = TextEditingController();
  late final FocusNode queryFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => queryFocus.requestFocus(),
    );
  }

  @override
  void dispose() {
    queryController.dispose();
    queryFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobSearchControllerProvider);
    final notifier = ref.read(jobSearchControllerProvider.notifier);
    ref.listen(jobSearchControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 32),
                sliver: SliverList.list(
                  children: [
                    _SearchHeader(
                      controller: queryController,
                      focusNode: queryFocus,
                      onChanged: notifier.queryChanged,
                      onSubmitted: notifier.submit,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 36),
                      child: _LocationField(
                        label: state.location.displayLabel ?? 'Địa điểm',
                        onTap: () => _pickLocation(notifier),
                      ),
                    ),
                    if (state.recentSearches.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _RecentHeader(onClear: notifier.clearRecent),
                      for (final item in state.recentSearches.take(4))
                        _RecentItem(
                          label: item,
                          onTap: () {
                            queryController.text = item;
                            queryController.selection = TextSelection.collapsed(
                              offset: item.length,
                            );
                            notifier.submit(item);
                          },
                          onRemove: () => notifier.removeRecent(item),
                        ),
                    ],
                    const SizedBox(height: 28),
                    Text(
                      state.query.trim().isEmpty
                          ? 'Gợi ý việc làm phù hợp'
                          : '${state.total} kết quả',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.isLoading && state.items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 70),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.status == JobSearchStatus.failure &&
                        state.items.isEmpty)
                      _ErrorView(onRetry: notifier.search)
                    else if (state.items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Center(
                          child: Text('Không tìm thấy việc làm phù hợp.'),
                        ),
                      )
                    else
                      for (final job in state.items) ...[
                        JobSummaryCard(
                          job: job,
                          saving: state.savingIds.contains(job.id),
                          onTap: () => context.push('/jobs/${job.id}'),
                          onSaveTap: () => notifier.toggleSaved(job.id),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickLocation(JobSearchController notifier) async {
    final selection = await SearchLocationSheet.show(context);
    if (selection != null) await notifier.selectLocation(selection);
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 32,
        height: 48,
        child: IconButton(
          onPressed: context.pop,
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 21),
        ),
      ),
      const SizedBox(width: 4),
      Expanded(
        child: SizedBox(
          height: 48,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Tìm việc theo vị trí',
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                color: Color(0x801A1A1A),
              ),
              prefixIcon: const Icon(Icons.search_rounded, size: 23),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Color(0xFF6155F5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Color(0xFF6155F5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(
                  color: Color(0xFF6155F5),
                  width: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _LocationField extends StatelessWidget {
  const _LocationField({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 46,
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(AppIcons.location, color: Color(0x991A1A1A)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RecentHeader extends StatelessWidget {
  const _RecentHeader({required this.onClear});
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 32,
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Đã tìm kiếm gần đây',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: onClear,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(72, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Xóa tất cả',
            style: TextStyle(color: Color(0xFFFF4848)),
          ),
        ),
      ],
    ),
  );
}

class _RecentItem extends StatelessWidget {
  const _RecentItem({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });
  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 36,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x141A1A1A))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 15),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 19),
          ),
        ],
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 60),
    child: Center(
      child: OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
    ),
  );
}
