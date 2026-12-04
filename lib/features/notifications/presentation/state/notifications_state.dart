import '../../domain/notification_models.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.category = NotificationCategory.all,
    this.unreadCount = 0,
    this.total = 0,
    this.page = 0,
    this.totalPages = 1,
    this.loadingMore = false,
    this.markingIds = const {},
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final NotificationCategory category;
  final int unreadCount;
  final int total;
  final int page;
  final int totalPages;
  final bool loadingMore;
  final Set<String> markingIds;
  final String? errorMessage;

  bool get hasData => items.isNotEmpty;
  bool get canLoadMore => page < totalPages;
  NotificationServerFilter get serverFilter =>
      category == NotificationCategory.unread
      ? NotificationServerFilter.unread
      : NotificationServerFilter.all;

  List<AppNotification> get visibleItems => switch (category) {
    NotificationCategory.all || NotificationCategory.unread => items,
    _ =>
      items.where((item) => item.category == category).toList(growable: false),
  };

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    NotificationCategory? category,
    int? unreadCount,
    int? total,
    int? page,
    int? totalPages,
    bool? loadingMore,
    Set<String>? markingIds,
    String? errorMessage,
    bool clearError = false,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    category: category ?? this.category,
    unreadCount: unreadCount ?? this.unreadCount,
    total: total ?? this.total,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    loadingMore: loadingMore ?? this.loadingMore,
    markingIds: markingIds ?? this.markingIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
