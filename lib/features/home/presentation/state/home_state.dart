import '../../domain/home_models.dart';

enum HomeStatus { loading, success, refreshing, failure }

class HomeState {
  const HomeState({
    this.status = HomeStatus.loading,
    this.groups = const [],
    this.savingJobIds = const {},
    this.errorMessage,
  });

  final HomeStatus status;
  final List<HomeJobGroup> groups;
  final Set<String> savingJobIds;
  final String? errorMessage;

  bool get hasData => groups.isNotEmpty;

  HomeState copyWith({
    HomeStatus? status,
    List<HomeJobGroup>? groups,
    Set<String>? savingJobIds,
    String? errorMessage,
    bool clearError = false,
  }) => HomeState(
    status: status ?? this.status,
    groups: groups ?? this.groups,
    savingJobIds: savingJobIds ?? this.savingJobIds,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
