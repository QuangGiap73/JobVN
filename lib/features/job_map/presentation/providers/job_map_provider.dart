import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../discovery/domain/search_models.dart';
import '../../../discovery/presentation/providers/job_search_provider.dart';
import '../../../saved_jobs/presentation/providers/saved_jobs_provider.dart';
import '../../data/job_map_remote_data_source.dart';
import '../../data/job_map_repository_impl.dart';
import '../../domain/job_map_models.dart';
import '../../domain/job_map_repository.dart';
import '../state/job_map_state.dart';

final jobMapRepositoryProvider = Provider<JobMapRepository>(
  (ref) => JobMapRepositoryImpl(
    JobMapRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final jobMapControllerProvider =
    NotifierProvider.autoDispose<JobMapController, JobMapState>(
      JobMapController.new,
    );

class JobMapController extends Notifier<JobMapState> {
  MapViewport? _viewport;
  double? _latitude;
  double? _longitude;
  Timer? _queryDebounce;
  int _requestVersion = 0;
  int? _lastRequestedZoomLevel;

  @override
  JobMapState build() {
    ref.onDispose(() => _queryDebounce?.cancel());
    return const JobMapState();
  }

  void viewportChanged(MapViewport viewport, {bool initial = false}) {
    _viewport = viewport;
    if (initial && state.status == JobMapStatus.initial) {
      unawaited(load());
    } else if (_lastRequestedZoomLevel != null &&
        viewport.zoom.round() != _lastRequestedZoomLevel) {
      // API /jobs/map gom cụm theo `zoom`. Tự tải lại sau khi thao tác
      // pinch kết thúc để marker đổi qua lại giữa cluster và job point.
      _queryDebounce?.cancel();
      _queryDebounce = Timer(const Duration(milliseconds: 220), load);
    } else if (!initial && !state.needsAreaSearch) {
      state = state.copyWith(needsAreaSearch: true);
    }
  }

  void currentLocationChanged(double latitude, double longitude) {
    _latitude = latitude;
    _longitude = longitude;
  }

  void keywordChanged(String value) {
    state = state.copyWith(keyword: value);
    _queryDebounce?.cancel();
    _queryDebounce = Timer(const Duration(milliseconds: 500), load);
  }

  Future<void> radiusChanged(int radius) async {
    if (!JobMapQuery.supportedRadiusKm.contains(radius)) return;
    state = state.copyWith(radiusKm: radius);
    await load();
  }

  Future<void> load() async {
    final viewport = _viewport;
    if (viewport == null) return;
    _lastRequestedZoomLevel = viewport.zoom.round();
    final version = ++_requestVersion;
    if (!state.hasData) {
      state = state.copyWith(status: JobMapStatus.loading, clearError: true);
    }
    final location = _latitude != null && _longitude != null
        ? SearchLocationSelection.currentLocation(
            latitude: _latitude!,
            longitude: _longitude!,
          )
        : const SearchLocationSelection.all();
    try {
      final results = await Future.wait<Object>([
        ref
            .read(jobMapRepositoryProvider)
            .getMap(
              JobMapQuery(
                viewport: viewport,
                keyword: state.keyword,
                latitude: _latitude,
                longitude: _longitude,
                radiusKm: state.radiusKm,
              ),
            ),
        ref
            .read(discoveryRepositoryProvider)
            .searchJobs(
              JobSearchQuery(
                q: state.keyword,
                location: location,
                radiusKm: state.radiusKm,
                limit: 20,
              ),
            ),
      ]);
      if (!ref.mounted || version != _requestVersion) return;
      final map = results[0] as JobMapResult;
      final jobs = results[1] as JobSearchResult;
      state = state.copyWith(
        status: JobMapStatus.success,
        points: map.points,
        clusters: map.clusters,
        jobs: jobs.items,
        total: map.total,
        mapPointCount: map.mapPointCount,
        needsAreaSearch: false,
      );
    } on AppException catch (error) {
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: JobMapStatus.failure,
        errorMessage: error.message,
      );
    } catch (_) {
      if (!ref.mounted || version != _requestVersion) return;
      state = state.copyWith(
        status: JobMapStatus.failure,
        errorMessage: 'Không thể tải việc làm trên bản đồ.',
      );
    }
  }

  Future<void> toggleSaved(String jobId) async {
    final current = state.jobs.where((job) => job.id == jobId).firstOrNull;
    if (current == null ||
        current.saved == null ||
        state.savingIds.contains(jobId)) {
      return;
    }
    final previous = state.jobs;
    final shouldSave = current.saved != true;
    state = state.copyWith(
      jobs: [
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
      if (ref.mounted) {
        state = state.copyWith(savingIds: {...state.savingIds}..remove(jobId));
      }
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        jobs: previous,
        savingIds: {...state.savingIds}..remove(jobId),
        errorMessage: error.message,
      );
    }
  }
}
