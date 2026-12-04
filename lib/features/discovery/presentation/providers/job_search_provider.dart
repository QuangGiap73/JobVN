import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../saved_jobs/presentation/providers/saved_jobs_provider.dart';
import '../../data/discovery_remote_data_source.dart';
import '../../data/discovery_repository_impl.dart';
import '../../data/recent_search_storage.dart';
import '../../domain/discovery_repository.dart';
import '../../domain/search_models.dart';
import '../state/job_search_state.dart';

final discoveryRepositoryProvider = Provider<DiscoveryRepository>(
  (ref) => DiscoveryRepositoryImpl(
    DiscoveryRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
    RecentSearchStorage(),
  ),
);

final jobSearchControllerProvider =
    NotifierProvider.autoDispose<JobSearchController, JobSearchState>(
      JobSearchController.new,
    );

class JobSearchController extends Notifier<JobSearchState> {
  Timer? _debounce;
  int _requestVersion = 0;

  @override
  JobSearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(initialize);
    return const JobSearchState();
  }

  Future<void> initialize() async {
    final repository = ref.read(discoveryRepositoryProvider);
    final recent = await repository.getRecentSearches();
    if (!ref.mounted) return;
    state = state.copyWith(recentSearches: recent);
    await search();
  }

  void queryChanged(String value) {
    state = state.copyWith(query: value, clearError: true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), search);
  }

  Future<void> submit([String? value]) async {
    _debounce?.cancel();
    final query = (value ?? state.query).trim();
    state = state.copyWith(query: query);
    if (query.isNotEmpty) {
      final recent = await ref
          .read(discoveryRepositoryProvider)
          .saveRecentSearch(query);
      if (ref.mounted) state = state.copyWith(recentSearches: recent);
    }
    await search();
  }

  Future<void> selectLocation(SearchLocationSelection location) async {
    state = state.copyWith(location: location);
    await search();
  }

  Future<void> removeRecent(String value) async {
    final recent = await ref
        .read(discoveryRepositoryProvider)
        .removeRecentSearch(value);
    if (ref.mounted) state = state.copyWith(recentSearches: recent);
  }

  Future<void> clearRecent() async {
    await ref.read(discoveryRepositoryProvider).clearRecentSearches();
    if (ref.mounted) state = state.copyWith(recentSearches: const []);
  }

  Future<void> search() async {
    final version = ++_requestVersion;
    state = state.copyWith(status: JobSearchStatus.loading, clearError: true);
    try {
      final result = await ref
          .read(discoveryRepositoryProvider)
          .searchJobs(
            JobSearchQuery(q: state.query, location: state.location, limit: 20),
          );
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: JobSearchStatus.success,
        items: result.items,
        total: result.total,
      );
    } on AppException catch (error) {
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: JobSearchStatus.failure,
        errorMessage: error.message,
      );
    } catch (_) {
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: JobSearchStatus.failure,
        errorMessage: 'Không thể tải kết quả tìm kiếm.',
      );
    }
  }

  Future<void> toggleSaved(String jobId) async {
    final index = state.items.indexWhere((job) => job.id == jobId);
    if (index < 0 || state.savingIds.contains(jobId)) return;
    final current = state.items[index];
    if (current.saved == null) return;
    final shouldSave = current.saved != true;
    final previous = state.items;
    state = state.copyWith(
      items: [
        for (final job in previous)
          if (job.id == jobId) job.copyWith(saved: shouldSave) else job,
      ],
      savingIds: {...state.savingIds, jobId},
    );
    try {
      final repository = ref.read(savedJobsRepositoryProvider);
      if (shouldSave) {
        await repository.save(jobId);
      } else {
        await repository.remove(jobId);
      }
      if (!ref.mounted) return;
      state = state.copyWith(savingIds: {...state.savingIds}..remove(jobId));
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        items: previous,
        savingIds: {...state.savingIds}..remove(jobId),
        errorMessage: error.message,
      );
    }
  }
}
