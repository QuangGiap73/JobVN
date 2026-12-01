import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../domain/seeker_profile.dart';
import '../providers/experiences_provider.dart';
import '../state/experiences_state.dart';
import '../widgets/experience_form_card.dart';
import '../widgets/experience_summary_card.dart';

class ExperiencesPage extends ConsumerStatefulWidget {
  const ExperiencesPage({super.key});

  @override
  ConsumerState<ExperiencesPage> createState() => _ExperiencesPageState();
}

class _ExperiencesPageState extends ConsumerState<ExperiencesPage> {
  bool _initialized = false;
  bool _hasExperience = false;
  bool _showForm = false;
  WorkExperience? _editing;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(experiencesControllerProvider);
    if (!_initialized && state.status != ExperiencesStatus.loading) {
      _initialized = true;
      _hasExperience = state.experiences.isNotEmpty;
      _showForm = state.experiences.isEmpty && _hasExperience;
    }
    ref.listen(experiencesControllerProvider, (previous, next) {
      if (next.status == ExperiencesStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _showMessage(next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: state.status == ExperiencesStatus.loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6155F5)),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 24, 14, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _ExperiencesHeader(),
                      const SizedBox(height: 15),
                      const SizedBox(
                        width: double.infinity,
                        height: 24,
                        child: Text(
                          'Kinh nghiệm của bạn ?',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 20,
                            height: 1,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 11),
                      _ExperienceChoice(
                        label: 'Đã có kinh nghiệm',
                        selected: _hasExperience,
                        onTap: _chooseHasExperience,
                      ),
                      const SizedBox(height: 8),
                      _ExperienceChoice(
                        label: 'Chưa có kinh nghiệm',
                        selected: !_hasExperience,
                        onTap: _chooseNoExperience,
                      ),
                      const SizedBox(height: 16),
                      if (_hasExperience) ...[
                        for (final experience in state.experiences) ...[
                          ExperienceSummaryCard(
                            experience: experience,
                            onEdit: () => setState(() {
                              _editing = experience;
                              _showForm = true;
                            }),
                            onDelete: () => _confirmDelete(experience),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (!_showForm && state.experiences.length < 10)
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: () => setState(() {
                                _editing = null;
                                _showForm = true;
                              }),
                              icon: const Icon(Icons.add_rounded, size: 20),
                              label: const Text('Thêm kinh nghiệm'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF6155F5),
                                side: const BorderSide(
                                  color: Color(0xFF6155F5),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        if (_showForm)
                          ExperienceFormCard(
                            key: ValueKey(_editing?.id ?? 'new'),
                            initial: _editing,
                            isSaving: state.status == ExperiencesStatus.saving,
                            onCancel: state.experiences.isEmpty
                                ? null
                                : () => setState(() {
                                    _editing = null;
                                    _showForm = false;
                                  }),
                            onSave: (input) => _save(input),
                          ),
                      ] else
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: FilledButton(
                            onPressed: context.pop,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF6155F5),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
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

  void _chooseHasExperience() {
    setState(() {
      _hasExperience = true;
      if (ref.read(experiencesControllerProvider).experiences.isEmpty) {
        _showForm = true;
      }
    });
  }

  Future<void> _chooseNoExperience() async {
    final experiences = ref.read(experiencesControllerProvider).experiences;
    if (experiences.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Xóa toàn bộ kinh nghiệm?'),
          content: const Text(
            'Các kinh nghiệm đã lưu sẽ bị xóa và không thể hoàn tác.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      for (final item in [...experiences]) {
        final deleted = await ref
            .read(experiencesControllerProvider.notifier)
            .delete(item.id);
        if (!deleted) return;
      }
    }
    if (!mounted) return;
    setState(() {
      _hasExperience = false;
      _showForm = false;
      _editing = null;
    });
  }

  Future<bool> _save(SaveExperienceInput input) async {
    final saved = await ref
        .read(experiencesControllerProvider.notifier)
        .save(id: _editing?.id, input: input);
    if (!mounted || !saved) return false;
    setState(() {
      _editing = null;
      _showForm = false;
      _hasExperience = true;
    });
    _showMessage('Đã lưu kinh nghiệm làm việc.');
    return true;
  }

  Future<void> _confirmDelete(WorkExperience experience) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa kinh nghiệm?'),
        content: Text('Bạn có chắc muốn xóa “${experience.position}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await ref
        .read(experiencesControllerProvider.notifier)
        .delete(experience.id);
    if (!mounted || !deleted) return;
    final empty = ref.read(experiencesControllerProvider).experiences.isEmpty;
    setState(() {
      if (empty) {
        _hasExperience = false;
        _showForm = false;
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ExperienceChoice extends StatelessWidget {
  const _ExperienceChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 15,
          height: 15,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: selected
                  ? const Color(0xFF6155F5)
                  : const Color(0x801A1A1A),
            ),
          ),
          child: selected
              ? const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF6155F5),
                  ),
                )
              : null,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            height: 1,
            fontWeight: FontWeight.w500,
            color: Color(0xB31A1A1A),
          ),
        ),
      ],
    ),
  );
}

class _ExperiencesHeader extends StatelessWidget {
  const _ExperiencesHeader();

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
                  'Kinh nghiệm làm việc',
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
          'Chia sẻ những công việc bạn đã từng làm.',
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
