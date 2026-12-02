import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../jobs/presentation/widgets/job_summary_card.dart';
import '../../../location/domain/search_location.dart';
import '../../../location/presentation/providers/search_location_provider.dart';
import '../../../notifications/presentation/providers/notification_status_provider.dart';
import '../../../profiles/presentation/providers/seeker_profile_provider.dart';
import '../../domain/home_models.dart';
import '../providers/home_provider.dart';
import '../state/home_state.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/home_section_header.dart';
import '../widgets/home_welcome_header.dart';

class SeekerHomePage extends ConsumerWidget {
  const SeekerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountName = ref.watch(
      sessionControllerProvider.select((state) => state.account?.fullName),
    );
    final profile = ref.watch(
      seekerProfileControllerProvider.select((state) => state.profile),
    );
    final state = ref.watch(homeControllerProvider);
    final locationState = ref.watch(searchLocationProvider);
    final unreadCount = switch (ref.watch(notificationUnreadCountProvider)) {
      AsyncData(:final value) => value,
      _ => 0,
    };
    final fullName = profile?.fullName.trim().isNotEmpty == true
        ? profile!.fullName
        : accountName ?? 'Bạn';
    if (locationState case AsyncData(:final value)) {
      Future.microtask(
        () => ref.read(homeControllerProvider.notifier).locationChanged(value),
      );
    }

    ref.listen(homeControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage &&
          next.hasData) {
        _message(context, next.errorMessage!);
      }
    });
    ref.listen<AsyncValue<SearchLocation>>(searchLocationProvider, (
      previous,
      next,
    ) {
      if (next case AsyncData(:final value)) {
        Future.microtask(
          () =>
              ref.read(homeControllerProvider.notifier).locationChanged(value),
        );
        final previousStatus = switch (previous) {
          AsyncData(:final value) => value.status,
          _ => null,
        };
        if (!value.hasCoordinates && value.status != previousStatus) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) _showLocationMessage(context, ref, value);
          });
        }
      }
    });

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: const Color(0xFF6155F5),
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: 700,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 24, 14, 124),
              sliver: SliverList.list(
                children: [
                  HomeWelcomeHeader(
                    fullName: fullName,
                    avatarUrl: profile?.avatarUrl,
                  ),
                  const SizedBox(height: 20),
                  HomeSearchBar(
                    unreadCount: unreadCount,
                    onSearchTap: () =>
                        _comingSoon(context, 'Tìm kiếm việc làm'),
                    onNotificationTap: () => _comingSoon(context, 'Thông báo'),
                  ),
                  const SizedBox(height: 11),
                  ..._content(context, ref, state),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, HomeState state) {
    if (state.status == HomeStatus.loading && !state.hasData) {
      return const [_HomeLoadingView()];
    }
    if (state.status == HomeStatus.failure && !state.hasData) {
      return [
        _HomeErrorView(
          message: state.errorMessage ?? 'Không thể tải việc làm.',
          onRetry: ref.read(homeControllerProvider.notifier).load,
        ),
      ];
    }
    if (state.groups.isEmpty) return const [_HomeEmptyView()];

    return [
      for (
        var groupIndex = 0;
        groupIndex < state.groups.length;
        groupIndex++
      ) ...[
        if (groupIndex > 0) const SizedBox(height: 7),
        HomeSectionHeader(
          title: _groupTitle(state.groups[groupIndex].key),
          onViewAll: () => _comingSoon(
            context,
            'Danh sách ${_groupTitle(state.groups[groupIndex].key).toLowerCase()}',
          ),
        ),
        const SizedBox(height: 2),
        for (final job in state.groups[groupIndex].items) ...[
          RepaintBoundary(
            child: JobSummaryCard(
              job: job,
              saving: state.savingJobIds.contains(job.id),
              onTap: () => context.push('/jobs/${job.id}'),
              onSaveTap: () => _toggleSaved(context, ref, job),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    ];
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(notificationUnreadCountProvider);
    await ref.read(homeControllerProvider.notifier).load(refresh: true);
  }

  Future<void> _toggleSaved(
    BuildContext context,
    WidgetRef ref,
    JobCard job,
  ) async {
    if (job.saved == null) {
      _message(context, 'Không thể thay đổi trạng thái lưu của tin này.');
      return;
    }
    final wasSaved = job.saved == true;
    final success = await ref
        .read(homeControllerProvider.notifier)
        .toggleSaved(job.id);
    if (!context.mounted || !success) return;
    _message(context, wasSaved ? 'Đã bỏ lưu việc làm.' : 'Đã lưu việc làm.');
  }

  String _groupTitle(HomeGroupKey key) => switch (key) {
    HomeGroupKey.featured => 'Việc làm nổi bật',
    HomeGroupKey.urgent => 'Tuyển gấp',
    HomeGroupKey.newToday => 'Việc mới hôm nay',
    HomeGroupKey.weekend => 'Việc cuối tuần',
    HomeGroupKey.unknown => 'Việc làm phù hợp',
  };

  void _comingSoon(BuildContext context, String feature) {
    _message(context, '$feature sẽ được triển khai tiếp.');
  }

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _showLocationMessage(
    BuildContext context,
    WidgetRef ref,
    SearchLocation location,
  ) {
    final action = switch (location.status) {
      SearchLocationStatus.serviceDisabled => SnackBarAction(
        label: 'Bật GPS',
        onPressed: () async {
          await ref.read(locationRepositoryProvider).openLocationSettings();
          ref.invalidate(searchLocationProvider);
        },
      ),
      SearchLocationStatus.deniedForever => SnackBarAction(
        label: 'Cài đặt',
        onPressed: () async {
          await ref.read(locationRepositoryProvider).openAppSettings();
          ref.invalidate(searchLocationProvider);
        },
      ),
      SearchLocationStatus.denied ||
      SearchLocationStatus.failure => SnackBarAction(
        label: 'Thử lại',
        onPressed: () => ref.invalidate(searchLocationProvider),
      ),
      SearchLocationStatus.ready => null,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            location.errorMessage ?? 'Không thể lấy vị trí hiện tại.',
          ),
          action: action,
        ),
      );
  }
}

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 180,
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0x141A1A1A),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      const SizedBox(height: 10),
      for (var index = 0; index < 3; index++) ...[
        Container(
          width: double.infinity,
          height: 101,
          decoration: BoxDecoration(
            color: const Color(0x80FFFFFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x0D1A1A1A)),
          ),
        ),
        const SizedBox(height: 8),
      ],
    ],
  );
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 58),
    child: Center(
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 42,
            color: Color(0x806155F5),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x991A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}

class _HomeEmptyView extends StatelessWidget {
  const _HomeEmptyView();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 60),
    child: Center(
      child: Text(
        'Chưa có việc làm phù hợp.',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          color: Color(0x991A1A1A),
        ),
      ),
    ),
  );
}
