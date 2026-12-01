import '../../domain/seeker_profile.dart';

enum AvailabilityStatus { loading, idle, saving, failure }

class AvailabilityState {
  const AvailabilityState({
    this.selectedDay = WeekDay.monday,
    this.schedule = const {},
    this.status = AvailabilityStatus.loading,
    this.errorMessage,
  });

  final WeekDay selectedDay;
  final Map<WeekDay, Set<AvailabilitySlot>> schedule;
  final AvailabilityStatus status;
  final String? errorMessage;

  bool get isSaving => status == AvailabilityStatus.saving;
  Set<AvailabilitySlot> get selectedSlots => schedule[selectedDay] ?? const {};

  AvailabilityState copyWith({
    WeekDay? selectedDay,
    Map<WeekDay, Set<AvailabilitySlot>>? schedule,
    AvailabilityStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => AvailabilityState(
    selectedDay: selectedDay ?? this.selectedDay,
    schedule: schedule ?? this.schedule,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
