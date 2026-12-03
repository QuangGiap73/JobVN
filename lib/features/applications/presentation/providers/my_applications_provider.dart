import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/my_applications_remote_data_source.dart';
import '../../data/my_applications_repository_impl.dart';
import '../../domain/my_application.dart';
import '../../domain/my_applications_repository.dart';
import '../state/my_applications_state.dart';

final myApplicationsRepositoryProvider = Provider<MyApplicationsRepository>(
  (ref) => MyApplicationsRepositoryImpl(
    MyApplicationsRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final myApplicationsControllerProvider =
    NotifierProvider<MyApplicationsController, MyApplicationsState>(
      MyApplicationsController.new,
    );

class MyApplicationsController extends Notifier<MyApplicationsState> {
  Timer? _searchDebounce;
  int _requestVersion = 0;

  @override
  MyApplicationsState build() {
    ref.onDispose(() => _searchDebounce?.cancel());
    Future.microtask(load);
    return const MyApplicationsState();
  }

  Future<void> load({bool refresh = false}) async {
    final version = ++_requestVersion;
    state = state.copyWith(
      status: MyApplicationsLoadStatus.loading,
      items: refresh ? state.items : const [],
      page: refresh ? state.page : 0,
      clearError: true,
    );
    try {
      final result = await _request(page: 1);
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: MyApplicationsLoadStatus.success,
        items: result.items,
        total: result.total,
        page: result.page,
        totalPages: result.totalPages,
        statusCounts: result.statusCounts,
        loadingMore: false,
        clearError: true,
      );
    } on AppException catch (error) {
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: MyApplicationsLoadStatus.failure,
        loadingMore: false,
        errorMessage: error.message,
      );
    }
  }

  void queryChanged(String value) {
    state = state.copyWith(query: value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), load);
  }

  Future<void> applyFilter({
    required ApplicationStatus? status,
    required ApplicationSort sort,
  }) async {
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
      sort: sort,
    );
    await load();
  }

  Future<void> loadMore() async {
    if (state.loadingMore ||
        !state.hasMore ||
        state.status == MyApplicationsLoadStatus.loading) {
      return;
    }
    state = state.copyWith(loadingMore: true, clearError: true);
    final currentVersion = _requestVersion;
    try {
      final result = await _request(page: state.page + 1);
      if (!ref.mounted || currentVersion != _requestVersion) return;
      final knownIds = state.items.map((item) => item.id).toSet();
      state = state.copyWith(
        items: List.unmodifiable([
          ...state.items,
          ...result.items.where((item) => knownIds.add(item.id)),
        ]),
        total: result.total,
        page: result.page,
        totalPages: result.totalPages,
        statusCounts: result.statusCounts,
        loadingMore: false,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(loadingMore: false, errorMessage: error.message);
    }
  }

  Future<MyApplicationsPageData> _request({required int page}) => ref
      .read(myApplicationsRepositoryProvider)
      .list(
        page: page,
        query: state.query,
        status: state.statusFilter,
        sort: state.sort,
      );
}
