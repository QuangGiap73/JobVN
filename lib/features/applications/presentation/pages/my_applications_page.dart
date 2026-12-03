import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/my_application.dart';
import '../providers/my_applications_provider.dart';
import '../state/my_applications_state.dart';
import '../widgets/application_card.dart';
import '../widgets/application_filter_sheet.dart';

class MyApplicationsPage extends ConsumerStatefulWidget {
  const MyApplicationsPage({super.key});

  @override
  ConsumerState<MyApplicationsPage> createState() => _MyApplicationsPageState();
}

class _MyApplicationsPageState extends ConsumerState<MyApplicationsPage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 320) {
      ref.read(myApplicationsControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myApplicationsControllerProvider);
    ref.listen(myApplicationsControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage &&
          next.hasData) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: const Color(0xFF6155F5),
        onRefresh: () => ref
            .read(myApplicationsControllerProvider.notifier)
            .load(refresh: true),
        child: CustomScrollView(
          controller: _scrollController,
          cacheExtent: 700,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 24, 14, 124),
              sliver: SliverList.list(
                children: [
                  const Text(
                    'Ứng tuyển',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 24,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SearchAndFilter(
                    onChanged: ref
                        .read(myApplicationsControllerProvider.notifier)
                        .queryChanged,
                    filtered:
                        state.statusFilter != null ||
                        state.sort != ApplicationSort.newest,
                    onFilter: () => _showFilter(state),
                  ),
                  const SizedBox(height: 17),
                  Text(
                    '${state.total} đơn ứng tuyển',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: Color(0xCC1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 13),
                  ..._content(state),
                  if (state.loadingMore)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF6155F5),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(MyApplicationsState state) {
    if (state.status == MyApplicationsLoadStatus.loading && !state.hasData) {
      return const [_ApplicationsLoading()];
    }
    if (state.status == MyApplicationsLoadStatus.failure && !state.hasData) {
      return [
        _ApplicationsError(
          onRetry: ref.read(myApplicationsControllerProvider.notifier).load,
        ),
      ];
    }
    if (state.items.isEmpty) return const [_ApplicationsEmpty()];
    return [
      for (final application in state.items) ...[
        RepaintBoundary(
          child: ApplicationCard(
            key: ValueKey(application.id),
            application: application,
            onTap: () => _openDetail(application.id),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }

  Future<void> _showFilter(MyApplicationsState state) async {
    final result = await ApplicationFilterSheet.show(
      context,
      status: state.statusFilter,
      sort: state.sort,
      counts: state.statusCounts,
    );
    if (result == null || !mounted) return;
    await ref
        .read(myApplicationsControllerProvider.notifier)
        .applyFilter(status: result.status, sort: result.sort);
  }

  void _openDetail(String applicationId) {
    context.push('/applications/$applicationId');
  }
}

class _SearchAndFilter extends StatelessWidget {
  const _SearchAndFilter({
    required this.onChanged,
    required this.onFilter,
    required this.filtered,
  });
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;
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
            style: const TextStyle(fontFamily: 'Inter', fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Tìm đơn đã ứng tuyển',
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                height: 1,
                color: Color(0x801A1A1A),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 24,
                color: Color(0x991A1A1A),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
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
            color: filtered ? const Color(0xFFE9E7FF) : Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onFilter,
              customBorder: const CircleBorder(),
              child: Icon(
                Icons.tune_rounded,
                size: 24,
                color: filtered
                    ? const Color(0xFF6155F5)
                    : const Color(0xFF1A1A1A),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ApplicationsLoading extends StatelessWidget {
  const _ApplicationsLoading();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var index = 0; index < 3; index++) ...[
        Container(
          height: 116,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ],
  );
}

class _ApplicationsEmpty extends StatelessWidget {
  const _ApplicationsEmpty();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 70),
    child: Center(
      child: Text(
        'Chưa có đơn ứng tuyển phù hợp.',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          color: Color(0x991A1A1A),
        ),
      ),
    ),
  );
}

class _ApplicationsError extends StatelessWidget {
  const _ApplicationsError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 60),
    child: Center(
      child: OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
    ),
  );
}
