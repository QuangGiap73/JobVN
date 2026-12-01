import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../providers/skills_provider.dart';
import '../state/skills_state.dart';
import '../widgets/skill_editor_card.dart';

class SkillsPage extends ConsumerStatefulWidget {
  const SkillsPage({super.key});

  @override
  ConsumerState<SkillsPage> createState() => _SkillsPageState();
}

class _SkillsPageState extends ConsumerState<SkillsPage> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(skillsControllerProvider);
    ref.listen(skillsControllerProvider, (previous, next) {
      if (next.status == SkillsStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _showMessage(next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: state.status == SkillsStatus.loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6155F5)),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 24, 14, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SkillsHeader(),
                      const SizedBox(height: 14),
                      SkillEditorCard(
                        skills: state.skills,
                        suggestions: suggestedSkills,
                        inputController: _inputController,
                        onAdd: _addInputSkill,
                        onRemove: ref
                            .read(skillsControllerProvider.notifier)
                            .removeSkill,
                        onSuggestionTap: _addSuggestion,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton(
                          onPressed: state.isSaving ? null : _save,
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
                                  width: 21,
                                  height: 21,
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
                                    height: 1,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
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

  void _addInputSkill() {
    final error = ref
        .read(skillsControllerProvider.notifier)
        .addSkill(_inputController.text);
    if (error != null) {
      _showMessage(error);
      return;
    }
    _inputController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _addSuggestion(String skill) {
    final error = ref.read(skillsControllerProvider.notifier).addSkill(skill);
    if (error != null) _showMessage(error);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await ref.read(skillsControllerProvider.notifier).save();
    if (!mounted || !saved) return;
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Đã lưu danh sách kỹ năng.')),
      );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SkillsHeader extends StatelessWidget {
  const _SkillsHeader();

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
                  'Kỹ năng',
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
        height: 34,
        width: double.infinity,
        child: Text(
          'Cập nhật kỹ năng của bạn để nhà tuyển dụng hiểu rõ hơn về bạn.',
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
