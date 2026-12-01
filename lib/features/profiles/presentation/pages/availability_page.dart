import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../providers/availability_provider.dart';
import '../state/availability_state.dart';
import '../widgets/availability_editor_card.dart';
import '../widgets/availability_summary_card.dart';

class AvailabilityPage extends ConsumerWidget {
  const AvailabilityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(availabilityControllerProvider);
    final controller = ref.read(availabilityControllerProvider.notifier);
    ref.listen(availabilityControllerProvider, (previous, next) {
      if (next.status == AvailabilityStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: state.status == AvailabilityStatus.loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6155F5)),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 24, 14, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _AvailabilityHeader(),
                      const SizedBox(height: 14),
                      AvailabilityEditorCard(
                        selectedDay: state.selectedDay,
                        schedule: state.schedule,
                        onDaySelected: controller.selectDay,
                        onSlotToggled: controller.toggleSlot,
                      ),
                      const SizedBox(height: 14),
                      AvailabilitySummaryCard(
                        schedule: state.schedule,
                        onClear: controller.clearAll,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton(
                          onPressed: state.isSaving
                              ? null
                              : () => _save(context, ref),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF6155F5),
                            disabledBackgroundColor: const Color(0x996155F5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: state.isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Lưu thay đổi',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final saved = await ref
        .read(availabilityControllerProvider.notifier)
        .save();
    if (!context.mounted || !saved) return;
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Đã lưu lịch rảnh.')));
  }
}

class _AvailabilityHeader extends StatelessWidget {
  const _AvailabilityHeader();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        onTap: context.pop,
        borderRadius: BorderRadius.circular(8),
        child: Transform.translate(
          offset: const Offset(-5, 0),
          child: const SizedBox(
            height: 29,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chevron_left_rounded,
                  size: 30,
                  weight: 700,
                  color: Color(0xFF1A1A1A),
                ),
                Text(
                  'Lịch rảnh',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 5),
      const SizedBox(
        width: double.infinity,
        height: 34,
        child: Text(
          'Chọn những ngày và buổi bạn có thể đi làm. Bạn có thể cập nhật lịch bất cứ lúc nào.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Color(0x991A1A1A),
          ),
        ),
      ),
    ],
  );
}
