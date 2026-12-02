import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../location/domain/search_location.dart';
import '../../../saved_jobs/presentation/providers/saved_jobs_provider.dart';
import '../../data/home_remote_data_source.dart';
import '../../data/home_repository_impl.dart';
import '../../domain/home_models.dart';
import '../../domain/home_repository.dart';
import '../state/home_state.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(
    HomeRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final homeControllerProvider =
    NotifierProvider.autoDispose<HomeController, HomeState>(HomeController.new);

class HomeController extends Notifier<HomeState> {
  HomeQuery _query = const HomeQuery();
  int _requestVersion = 0;

  @override
  HomeState build() {
    final cache = ref.keepAlive();
    Timer? disposalTimer;
    ref.onCancel(() {
      disposalTimer = Timer(const Duration(minutes: 5), cache.close);
    });
    ref.onResume(() => disposalTimer?.cancel());
    ref.onDispose(() => disposalTimer?.cancel());
    Future.microtask(load);
    return const HomeState();
  }

  Future<void> locationChanged(SearchLocation location) async {
    if (!location.hasCoordinates) return;
    if (_query.latitude == location.latitude &&
        _query.longitude == location.longitude) {
      return;
    }
    _query = HomeQuery(
      latitude: location.latitude,
      longitude: location.longitude,
    );
    await load(refresh: state.hasData);
  }

  Future<void> load({bool refresh = false}) async {
    if (state.status == HomeStatus.refreshing) return;
    final requestVersion = ++_requestVersion;
    state = state.copyWith(
      status: refresh && state.hasData
          ? HomeStatus.refreshing
          : HomeStatus.loading,
      clearError: true,
    );
    try {
      final result = await ref.read(homeRepositoryProvider).getHome(_query);
      if (!ref.mounted || requestVersion != _requestVersion) return;
      state = state.copyWith(
        status: HomeStatus.success,
        groups: result.groups,
        clearError: true,
      );
    } on AppException catch (error) {
      if (!ref.mounted || requestVersion != _requestVersion) return;
      state = state.copyWith(
        status: HomeStatus.failure,
        errorMessage: error.message,
      );
    }
  }

  Future<bool> toggleSaved(String jobId) async {
    if (state.savingJobIds.contains(jobId)) return false;
    final previousGroups = state.groups;
    final current = _findJob(jobId);
    if (current == null || current.saved == null) return false;
    final shouldSave = current.saved != true;
    state = state.copyWith(
      groups: _updateSaved(previousGroups, jobId, shouldSave),
      savingJobIds: {...state.savingJobIds, jobId},
      clearError: true,
    );
    try {
      final repository = ref.read(savedJobsRepositoryProvider);
      if (shouldSave) {
        await repository.save(jobId);
      } else {
        await repository.remove(jobId);
      }
      if (!ref.mounted) return false;
      state = state.copyWith(
        savingJobIds: {...state.savingJobIds}..remove(jobId),
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        groups: previousGroups,
        savingJobIds: {...state.savingJobIds}..remove(jobId),
        errorMessage: error.message,
      );
      return false;
    }
  }

  JobCard? _findJob(String id) {
    for (final group in state.groups) {
      for (final job in group.items) {
        if (job.id == id) return job;
      }
    }
    return null;
  }

  List<HomeJobGroup> _updateSaved(
    List<HomeJobGroup> groups,
    String id,
    bool saved,
  ) => groups
      .map(
        (group) => group.copyWith(
          items: group.items
              .map((job) => job.id == id ? job.copyWith(saved: saved) : job)
              .toList(growable: false),
        ),
      )
      .toList(growable: false);
}
