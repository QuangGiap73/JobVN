import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/seeker_profile.dart';
import '../state/availability_state.dart';
import 'seeker_profile_provider.dart';

final availabilityControllerProvider =
    NotifierProvider.autoDispose<AvailabilityController, AvailabilityState>(
      AvailabilityController.new,
    );

class AvailabilityController extends Notifier<AvailabilityState> {
  @override
  AvailabilityState build() {
    Future.microtask(load);
    return const AvailabilityState();
  }

  Future<void> load() async {
    try {
      var profile = ref.read(seekerProfileControllerProvider).profile;
      profile ??= await ref.read(seekerProfileRepositoryProvider).getOverview();
      if (!ref.mounted) return;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      final schedule = _emptySchedule();
      for (final item in profile.availability) {
        schedule[item.day] = Set.unmodifiable(item.slots);
      }
      state = AvailabilityState(
        schedule: Map.unmodifiable(schedule),
        status: AvailabilityStatus.idle,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = AvailabilityState(
        schedule: Map.unmodifiable(_emptySchedule()),
        status: AvailabilityStatus.failure,
        errorMessage: error.message,
      );
    }
  }

  void selectDay(WeekDay day) => state = state.copyWith(selectedDay: day);

  void toggleSlot(AvailabilitySlot slot) {
    final schedule = _mutableCopy(state.schedule);
    final slots = schedule[state.selectedDay]!;
    slots.contains(slot) ? slots.remove(slot) : slots.add(slot);
    state = state.copyWith(
      schedule: _freeze(schedule),
      status: AvailabilityStatus.idle,
      clearError: true,
    );
  }

  void clearAll() => state = state.copyWith(
    schedule: _freeze(_emptySchedule()),
    status: AvailabilityStatus.idle,
    clearError: true,
  );

  Future<bool> save() async {
    if (state.isSaving) return false;
    state = state.copyWith(status: AvailabilityStatus.saving, clearError: true);
    final days = [
      for (final day in WeekDay.values)
        if ((state.schedule[day] ?? const {}).isNotEmpty)
          AvailabilityDay(day: day, slots: state.schedule[day]!),
    ];
    try {
      final profile = await ref
          .read(seekerProfileRepositoryProvider)
          .updateAvailability(AvailabilityUpdate(days));
      if (!ref.mounted) return false;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      final schedule = _emptySchedule();
      for (final item in profile.availability) {
        schedule[item.day] = Set.unmodifiable(item.slots);
      }
      state = state.copyWith(
        schedule: _freeze(schedule),
        status: AvailabilityStatus.idle,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: AvailabilityStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  static Map<WeekDay, Set<AvailabilitySlot>> _emptySchedule() => {
    for (final day in WeekDay.values) day: <AvailabilitySlot>{},
  };

  static Map<WeekDay, Set<AvailabilitySlot>> _mutableCopy(
    Map<WeekDay, Set<AvailabilitySlot>> source,
  ) => {
    for (final day in WeekDay.values)
      day: Set<AvailabilitySlot>.from(source[day] ?? const {}),
  };

  static Map<WeekDay, Set<AvailabilitySlot>> _freeze(
    Map<WeekDay, Set<AvailabilitySlot>> source,
  ) => Map.unmodifiable({
    for (final entry in source.entries)
      entry.key: Set<AvailabilitySlot>.unmodifiable(entry.value),
  });
}
