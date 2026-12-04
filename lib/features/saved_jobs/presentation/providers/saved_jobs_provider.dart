import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/saved_jobs_remote_data_source.dart';
import '../../data/saved_jobs_repository_impl.dart';
import '../../domain/saved_jobs_repository.dart';
import '../state/saved_jobs_state.dart';

final savedJobsRepositoryProvider = Provider<SavedJobsRepository>(
  (ref) => SavedJobsRepositoryImpl(
    SavedJobsRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final savedJobsControllerProvider =
    NotifierProvider.autoDispose<SavedJobsController, SavedJobsState>(
      SavedJobsController.new,
    );

class SavedJobsController extends Notifier<SavedJobsState> {
  @override
  SavedJobsState build() {
    Future.microtask(load);
    return const SavedJobsState();
  }

  Future<void> load({bool refresh = false}) async {
    state = state.copyWith(
      status: refresh ? SavedJobsStatus.refreshing : SavedJobsStatus.loading,
      clearError: true,
    );
    try {
      final result = await ref.read(savedJobsRepositoryProvider).list();
      if (!ref.mounted) return;
      state = state.copyWith(
        status: SavedJobsStatus.success,
        items: result.items,
        total: result.total,
        clearError: true,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: SavedJobsStatus.failure,
        errorMessage: error.message,
      );
    }
  }

  void queryChanged(String value) => state = state.copyWith(query: value);

  void applyFilter(SavedJobsFilter filter) =>
      state = state.copyWith(filter: filter);

  void clearFilter() => state = state.copyWith(filter: const SavedJobsFilter());

  Future<bool> remove(String jobId) async {
    if (state.removingIds.contains(jobId)) return false;
    final previousItems = state.items;
    final previousTotal = state.total;
    state = state.copyWith(
      items: previousItems.where((item) => item.jobId != jobId).toList(),
      total: previousTotal > 0 ? previousTotal - 1 : 0,
      removingIds: {...state.removingIds, jobId},
      clearError: true,
    );
    try {
      await ref.read(savedJobsRepositoryProvider).remove(jobId);
      if (!ref.mounted) return false;
      state = state.copyWith(
        removingIds: {...state.removingIds}..remove(jobId),
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: SavedJobsStatus.failure,
        items: previousItems,
        total: previousTotal,
        removingIds: {...state.removingIds}..remove(jobId),
        errorMessage: error.message,
      );
      return false;
    }
  }
}
