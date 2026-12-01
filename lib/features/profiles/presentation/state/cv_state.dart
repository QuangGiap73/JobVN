import '../../domain/cv.dart';

enum CvStatus { loading, idle, uploading, mutating, failure }

class CvState {
  const CvState({
    this.items = const [],
    this.status = CvStatus.loading,
    this.uploadProgress = 0,
    this.errorMessage,
  });

  final List<CvItem> items;
  final CvStatus status;
  final double uploadProgress;
  final String? errorMessage;

  bool get isBusy =>
      status == CvStatus.uploading || status == CvStatus.mutating;

  CvState copyWith({
    List<CvItem>? items,
    CvStatus? status,
    double? uploadProgress,
    String? errorMessage,
    bool clearError = false,
  }) => CvState(
    items: items ?? this.items,
    status: status ?? this.status,
    uploadProgress: uploadProgress ?? this.uploadProgress,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
