import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/notification_models.dart';
import '../providers/notification_status_provider.dart';
import '../state/notifications_state.dart';
import '../widgets/notification_filter_bar.dart';
import '../widgets/notification_list_tile.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  late final ScrollController scrollController;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (scrollController.hasClients &&
        scrollController.position.extentAfter < 360) {
      ref.read(notificationsControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsControllerProvider);
    ref.listen(notificationsControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage &&
          next.hasData) {
        _message(next.errorMessage!);
      }
    });

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFFFAF9FC),
          image: DecorationImage(
            image: AssetImage('assets/images/home/backgroud_home_A.png'),
            fit: BoxFit.cover,
            opacity: .52,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _header(state),
              const SizedBox(height: 12),
              NotificationFilterBar(
                selected: state.category,
                onSelected: ref
                    .read(notificationsControllerProvider.notifier)
                    .categoryChanged,
              ),
              const SizedBox(height: 8),
              Expanded(child: _content(state)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(NotificationsState state) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
    child: Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: context.pop,
          child: const SizedBox(
            width: 24,
            height: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.chevron_left_rounded,
                size: 29,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Thông báo',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              height: 29 / 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ),
        if (state.unreadCount > 0)
          TextButton(
            onPressed: ref
                .read(notificationsControllerProvider.notifier)
                .markAllRead,
            child: const Text(
              'Đọc tất cả',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6155F5),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _content(NotificationsState state) {
    if (state.status == NotificationsStatus.loading && !state.hasData) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF6155F5)),
      );
    }
    if (state.status == NotificationsStatus.failure && !state.hasData) {
      return _ErrorView(
        message: state.errorMessage ?? 'Không thể tải thông báo.',
        onRetry: ref.read(notificationsControllerProvider.notifier).load,
      );
    }
    final items = state.visibleItems;
    if (items.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFF6155F5),
        onRefresh: () => ref
            .read(notificationsControllerProvider.notifier)
            .load(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 150),
            Icon(
              Icons.notifications_none_rounded,
              size: 54,
              color: Color(0x4D6155F5),
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Chưa có thông báo phù hợp.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }

    final widgets = <Widget>[];
    DateTime? previousDay;
    for (final notification in items) {
      final day = DateTime(
        notification.createdAt.year,
        notification.createdAt.month,
        notification.createdAt.day,
      );
      if (previousDay != day) {
        widgets.add(_DateHeader(date: day));
        previousDay = day;
      }
      widgets.add(
        NotificationListTile(
          notification: notification,
          onTap: () => _open(notification),
        ),
      );
      widgets.add(
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Divider(height: 1, color: Color(0x161A1A1A)),
        ),
      );
    }
    if (state.loadingMore) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.all(18),
          child: Center(
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF6155F5),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF6155F5),
      onRefresh: () => ref
          .read(notificationsControllerProvider.notifier)
          .load(refresh: true),
      child: ListView(
        controller: scrollController,
        cacheExtent: 700,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        children: widgets,
      ),
    );
  }

  Future<void> _open(AppNotification notification) async {
    final target = await ref
        .read(notificationsControllerProvider.notifier)
        .open(notification);
    if (!mounted) return;
    if (target == null) {
      _message('Nội dung này không còn khả dụng.');
      return;
    }
    switch (target.kind) {
      case NotificationTargetKind.job:
        await context.push('/jobs/${target.id}');
        return;
      case NotificationTargetKind.seekerApplication:
        await context.push('/applications/${target.id}');
        return;
      case NotificationTargetKind.account:
        context.go('/home');
        return;
      default:
        _message('Màn hình đích này đang được hoàn thiện.');
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
    child: Text(
      _label(date),
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        height: 1,
        fontWeight: FontWeight.w500,
        color: Color(0xB31A1A1A),
      ),
    ),
  );

  String _label(DateTime value) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(value).inDays;
    if (difference == 0) return 'Hôm nay';
    if (difference == 1) return 'Hôm qua';
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/${value.year}';
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}
