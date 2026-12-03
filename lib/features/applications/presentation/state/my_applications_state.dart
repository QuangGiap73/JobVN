import '../../domain/my_application.dart';

enum MyApplicationsLoadStatus { loading, success, failure }

class MyApplicationsState {
  const MyApplicationsState({
    this.status = MyApplicationsLoadStatus.loading,
    this.items = const [],
    this.total = 0,
    this.page = 0,
    this.totalPages = 1,
    this.statusCounts = const ApplicationStatusCounts(),
    this.query = '',
    this.statusFilter,
    this.sort = ApplicationSort.newest,
    this.loadingMore = false,
    this.errorMessage,
  });

  final MyApplicationsLoadStatus status;
  final List<MyApplication> items;
  final int total;
  final int page;
  final int totalPages;
  final ApplicationStatusCounts statusCounts;
  final String query;
  final ApplicationStatus? statusFilter;
  final ApplicationSort sort;
  final bool loadingMore;
  final String? errorMessage;

  bool get hasMore => page < totalPages;
  bool get hasData => items.isNotEmpty;

  MyApplicationsState copyWith({
    MyApplicationsLoadStatus? status,
    List<MyApplication>? items,
    int? total,
    int? page,
    int? totalPages,
    ApplicationStatusCounts? statusCounts,
    String? query,
    ApplicationStatus? statusFilter,
    bool clearStatusFilter = false,
    ApplicationSort? sort,
    bool? loadingMore,
    String? errorMessage,
    bool clearError = false,
  }) => MyApplicationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    statusCounts: statusCounts ?? this.statusCounts,
    query: query ?? this.query,
    statusFilter: clearStatusFilter ? null : statusFilter ?? this.statusFilter,
    sort: sort ?? this.sort,
    loadingMore: loadingMore ?? this.loadingMore,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
