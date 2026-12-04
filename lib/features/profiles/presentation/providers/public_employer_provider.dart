import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../home/domain/home_models.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../jobs/presentation/providers/job_detail_provider.dart';
import '../../../saved_jobs/presentation/providers/saved_jobs_provider.dart';
import '../../data/public_employer_remote_data_source.dart';
import '../../data/public_employer_repository_impl.dart';
import '../../domain/public_employer.dart';
import '../../domain/public_employer_repository.dart';
import '../state/public_employer_state.dart';

final publicEmployerRepositoryProvider = Provider<PublicEmployerRepository>(
  (ref) => PublicEmployerRepositoryImpl(
    PublicEmployerRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final publicEmployerControllerProvider = NotifierProvider.autoDispose
    .family<PublicEmployerController, PublicEmployerState, String>(
      PublicEmployerController.new,
    );

class PublicEmployerController extends Notifier<PublicEmployerState> {
  PublicEmployerController(this.employerId);
  final String employerId;

  @override
  PublicEmployerState build() {
    Future.microtask(load);
    return const PublicEmployerState();
  }

  void setTab(PublicEmployerTab tab) {
    if (state.tab == tab) return;
    state = state.copyWith(tab: tab, clearActionMessage: true);
  }

  Future<void> load({bool refresh = false}) async {
    if (!refresh) {
      state = state.copyWith(
        status: PublicEmployerStatus.loading,
        clearError: true,
        clearActionMessage: true,
      );
    }

    try {
      final repo = ref.read(publicEmployerRepositoryProvider);
      final employerFuture = repo.getEmployer(employerId);
      final jobsFuture = repo
          .getEmployerJobs(employerId, page: 1, limit: 20)
          .catchError(
            (_) => const EmployerJobsPage(
              items: [],
              total: 0,
              page: 1,
              limit: 20,
              totalPages: 1,
            ),
          );
      final followFuture = repo
          .getFollowStatus(employerId)
          .catchError((_) => null);

      final employer = await employerFuture;
      final jobsPage = await jobsFuture;
      final followStatus = await followFuture;
      if (!ref.mounted) return;

      state = state.copyWith(
        status: PublicEmployerStatus.ready,
        employer: employer,
        followStatus: followStatus,
        clearFollowStatus: followStatus == null,
        jobs: jobsPage.items,
        jobsTotal: jobsPage.total,
        jobsPage: jobsPage.page,
        jobsTotalPages: jobsPage.totalPages,
        clearError: true,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      if (state.employer != null) {
        state = state.copyWith(actionMessage: error.message);
      } else {
        state = state.copyWith(
          status: PublicEmployerStatus.failure,
          errorMessage: error.message,
        );
      }
    }
  }

  Future<void> loadMoreJobs() async {
    if (state.loadingMoreJobs || !state.hasMoreJobs) return;
    state = state.copyWith(loadingMoreJobs: true, clearActionMessage: true);
    try {
      final next = await ref
          .read(publicEmployerRepositoryProvider)
          .getEmployerJobs(employerId, page: state.jobsPage + 1, limit: 20);
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingMoreJobs: false,
        jobs: List.unmodifiable([...state.jobs, ...next.items]),
        jobsTotal: next.total,
        jobsPage: next.page,
        jobsTotalPages: next.totalPages,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingMoreJobs: false,
        actionMessage: error.message,
      );
    }
  }

  Future<void> toggleFollow() async {
    if (state.mutatingFollow) return;
    state = state.copyWith(mutatingFollow: true, clearActionMessage: true);
    try {
      final repo = ref.read(publicEmployerRepositoryProvider);
      if (state.isFollowing) {
        await repo.unfollow(employerId);
        if (!ref.mounted) return;
        state = state.copyWith(
          mutatingFollow: false,
          followStatus: const EmployerFollowStatus(
            following: false,
            notifyNewJobs: false,
          ),
          actionMessage: 'Đã bỏ theo dõi nhà tuyển dụng.',
        );
      } else {
        final updated = await repo.setFollow(employerId, notifyNewJobs: true);
        if (!ref.mounted) return;
        state = state.copyWith(
          mutatingFollow: false,
          followStatus: updated,
          actionMessage:
              'Đã theo dõi và bật thông báo tin mới từ nhà tuyển dụng.',
        );
      }
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        mutatingFollow: false,
        actionMessage: error.message,
      );
    }
  }

  Future<void> toggleNotifyNewJobs() async {
    if (state.mutatingFollow || !state.isFollowing) return;
    final nextNotify = !state.notifyNewJobs;
    state = state.copyWith(mutatingFollow: true, clearActionMessage: true);
    try {
      final updated = await ref
          .read(publicEmployerRepositoryProvider)
          .setFollow(employerId, notifyNewJobs: nextNotify);
      if (!ref.mounted) return;
      state = state.copyWith(
        mutatingFollow: false,
        followStatus: updated,
        actionMessage: updated.notifyNewJobs
            ? 'Đã bật thông báo khi có tin tuyển dụng mới.'
            : 'Đã tắt thông báo tin tuyển dụng mới.',
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        mutatingFollow: false,
        actionMessage: error.message,
      );
    }
  }

  Future<void> toggleSavedJob(JobCard job) async {
    if (state.savingJobIds.contains(job.id)) return;
    if (job.saved == null) {
      state = state.copyWith(
        actionMessage: 'Không thể thay đổi trạng thái lưu của tin này.',
      );
      return;
    }

    final nextSaving = {...state.savingJobIds, job.id};
    state = state.copyWith(savingJobIds: nextSaving, clearActionMessage: true);
    try {
      final repo = ref.read(savedJobsRepositoryProvider);
      final wasSaved = job.saved == true;
      if (wasSaved) {
        await repo.remove(job.id);
      } else {
        await repo.save(job.id);
      }
      if (!ref.mounted) return;

      final updatedJobs = state.jobs
          .map(
            (item) => item.id == job.id ? item.copyWith(saved: !wasSaved) : item,
          )
          .toList(growable: false);
      state = state.copyWith(
        jobs: updatedJobs,
        savingJobIds: {...state.savingJobIds}..remove(job.id),
        actionMessage: wasSaved ? 'Đã bỏ lưu việc làm.' : 'Đã lưu việc làm.',
      );
      ref.invalidate(homeControllerProvider);
      ref.invalidate(savedJobsControllerProvider);
      ref.invalidate(jobDetailProvider(job.id));
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        savingJobIds: {...state.savingJobIds}..remove(job.id),
        actionMessage: error.message,
      );
    }
  }
}
