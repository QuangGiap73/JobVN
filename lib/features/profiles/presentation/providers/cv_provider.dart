import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/cv_remote_data_source.dart';
import '../../data/cv_repository_impl.dart';
import '../../domain/cv_repository.dart';
import '../state/cv_state.dart';

final cvRepositoryProvider = Provider<CvRepository>(
  (ref) => CvRepositoryImpl(
    CvRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final cvControllerProvider =
    NotifierProvider.autoDispose<CvController, CvState>(CvController.new);

class CvController extends Notifier<CvState> {
  @override
  CvState build() {
    Future.microtask(load);
    return const CvState();
  }

  Future<void> load() async {
    try {
      final page = await ref.read(cvRepositoryProvider).list();
      if (!ref.mounted) return;
      state = CvState(items: page.items, status: CvStatus.idle);
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = CvState(status: CvStatus.failure, errorMessage: error.message);
    }
  }

  Future<bool> upload({
    required String name,
    required String contentType,
    required Uint8List bytes,
  }) async {
    if (state.isBusy) return false;
    if (state.items.length >= 5) {
      state = state.copyWith(
        status: CvStatus.failure,
        errorMessage: 'Bạn chỉ có thể lưu tối đa 5 CV.',
      );
      return false;
    }
    state = state.copyWith(
      status: CvStatus.uploading,
      uploadProgress: 0,
      clearError: true,
    );
    try {
      final item = await ref
          .read(cvRepositoryProvider)
          .upload(
            name: name,
            contentType: contentType,
            bytes: bytes,
            onProgress: (progress) {
              if (!ref.mounted) return;
              state = state.copyWith(uploadProgress: progress.clamp(0, 1));
            },
          );
      if (!ref.mounted) return false;
      state = CvState(
        items: List.unmodifiable([item, ...state.items]),
        status: CvStatus.idle,
        uploadProgress: 1,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: CvStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> rename(String id, String name) async {
    state = state.copyWith(status: CvStatus.mutating, clearError: true);
    try {
      final updated = await ref.read(cvRepositoryProvider).rename(id, name);
      if (!ref.mounted) return false;
      state = CvState(
        items: List.unmodifiable(
          state.items.map((item) => item.id == id ? updated : item),
        ),
        status: CvStatus.idle,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: CvStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> delete(String id) async {
    state = state.copyWith(status: CvStatus.mutating, clearError: true);
    try {
      await ref.read(cvRepositoryProvider).delete(id);
      if (!ref.mounted) return false;
      state = CvState(
        items: List.unmodifiable(state.items.where((item) => item.id != id)),
        status: CvStatus.idle,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: CvStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<Uri?> downloadUri(String id) async {
    try {
      return await ref.read(cvRepositoryProvider).downloadUri(id);
    } on AppException catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          status: CvStatus.failure,
          errorMessage: error.message,
        );
      }
      return null;
    }
  }
}
