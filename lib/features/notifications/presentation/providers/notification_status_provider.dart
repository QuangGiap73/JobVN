import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/notification_remote_data_source.dart';
import '../../data/notification_repository_impl.dart';
import '../../domain/notification_repository.dart';
import '../../domain/notification_models.dart';
import '../state/notifications_state.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepositoryImpl(
    NotificationRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
    accountId: ref.watch(
      sessionControllerProvider.select((state) => state.account?.id),
    ),
  ),
);

final notificationUnreadCountProvider = FutureProvider.autoDispose<int>((ref) {
  final cache = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 1), cache.close);
  ref.onDispose(timer.cancel);
  return ref
      .watch(notificationRepositoryProvider)
      .getStatus()
      .then((status) => status.unreadCount);
});

final notificationsControllerProvider =
    NotifierProvider.autoDispose<NotificationsController, NotificationsState>(
      NotificationsController.new,
    );

class NotificationsController extends Notifier<NotificationsState> {
  int _requestVersion = 0;

  @override
  NotificationsState build() {
    Future.microtask(load);
    return const NotificationsState();
  }

  Future<void> load({bool refresh = false}) async {
    if (state.status == NotificationsStatus.loading && !refresh) return;
    final version = ++_requestVersion;
    state = state.copyWith(
      status: NotificationsStatus.loading,
      items: refresh ? const [] : state.items,
      page: refresh ? 0 : state.page,
      clearError: true,
    );
    try {
      final result = await ref
          .read(notificationRepositoryProvider)
          .getNotifications(page: 1, filter: state.serverFilter);
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: NotificationsStatus.success,
        items: result.items,
        unreadCount: result.unreadCount,
        total: result.total,
        page: result.page,
        totalPages: result.totalPages,
        clearError: true,
      );
      ref.invalidate(notificationUnreadCountProvider);
    } catch (error) {
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: NotificationsStatus.failure,
        errorMessage: _message(error),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.canLoadMore) return;
    state = state.copyWith(loadingMore: true, clearError: true);
    try {
      final result = await ref
          .read(notificationRepositoryProvider)
          .getNotifications(page: state.page + 1, filter: state.serverFilter);
      if (!ref.mounted) return;
      final byId = {for (final item in state.items) item.id: item};
      for (final item in result.items) {
        byId[item.id] = item;
      }
      state = state.copyWith(
        status: NotificationsStatus.success,
        items: byId.values.toList(growable: false),
        unreadCount: result.unreadCount,
        total: result.total,
        page: result.page,
        totalPages: result.totalPages,
        loadingMore: false,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(loadingMore: false, errorMessage: _message(error));
    }
  }

  Future<void> categoryChanged(NotificationCategory category) async {
    if (category == state.category) return;
    final oldServerFilter = state.serverFilter;
    state = state.copyWith(category: category, clearError: true);
    if (oldServerFilter != state.serverFilter) await load(refresh: true);
  }

  Future<NotificationTarget?> open(AppNotification notification) async {
    if (notification.isUnread) await markRead(notification.id);
    try {
      return await ref
          .read(notificationRepositoryProvider)
          .getTarget(notification.id);
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(errorMessage: _message(error));
      }
      return null;
    }
  }

  Future<void> markRead(String id) async {
    final item = state.items.where((value) => value.id == id).firstOrNull;
    if (item == null || !item.isUnread || state.markingIds.contains(id)) return;
    final previous = state;
    final now = DateTime.now();
    final showingUnreadOnly = state.category == NotificationCategory.unread;
    state = state.copyWith(
      items: showingUnreadOnly
          ? state.items.where((value) => value.id != id).toList(growable: false)
          : [
              for (final value in state.items)
                if (value.id == id) value.copyWith(readAt: now) else value,
            ],
      unreadCount: (state.unreadCount - 1).clamp(0, state.unreadCount),
      total: showingUnreadOnly
          ? (state.total - 1).clamp(0, state.total)
          : state.total,
      markingIds: {...state.markingIds, id},
    );
    try {
      final unread = await ref
          .read(notificationRepositoryProvider)
          .markRead(id);
      if (!ref.mounted) return;
      state = state.copyWith(
        unreadCount: unread,
        markingIds: {...state.markingIds}..remove(id),
      );
      ref.invalidate(notificationUnreadCountProvider);
    } catch (error) {
      if (!ref.mounted) return;
      state = previous.copyWith(errorMessage: _message(error));
    }
  }

  Future<void> markAllRead() async {
    if (state.unreadCount == 0) return;
    final previous = state;
    final now = DateTime.now();
    final showingUnreadOnly = state.category == NotificationCategory.unread;
    state = state.copyWith(
      unreadCount: 0,
      items: showingUnreadOnly
          ? const []
          : [
              for (final item in state.items)
                if (item.isUnread) item.copyWith(readAt: now) else item,
            ],
      total: showingUnreadOnly ? 0 : state.total,
    );
    try {
      final unread = await ref
          .read(notificationRepositoryProvider)
          .markAllRead();
      if (!ref.mounted) return;
      state = state.copyWith(unreadCount: unread);
      ref.invalidate(notificationUnreadCountProvider);
    } catch (error) {
      if (!ref.mounted) return;
      state = previous.copyWith(errorMessage: _message(error));
    }
  }

  String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
