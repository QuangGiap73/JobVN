import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../domain/seeker_profile.dart';
import '../providers/educations_provider.dart';
import '../state/educations_state.dart';
import '../widgets/education_form_card.dart';
import '../widgets/education_summary_card.dart';

class EducationsPage extends ConsumerStatefulWidget {
  const EducationsPage({super.key});

  @override
  ConsumerState<EducationsPage> createState() => _EducationsPageState();
}

class _EducationsPageState extends ConsumerState<EducationsPage> {
  bool _initialized = false;
  bool _showForm = false;
  Education? _editing;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(educationsControllerProvider);
    if (!_initialized && state.status != EducationsStatus.loading) {
      _initialized = true;
      _showForm = state.educations.isEmpty;
    }
    ref.listen(educationsControllerProvider, (previous, next) {
      if (next.status == EducationsStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _showMessage(next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: state.status == EducationsStatus.loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6155F5)),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 24, 14, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _EducationHeader(),
                      const SizedBox(height: 14),
                      for (final education in state.educations) ...[
                        EducationSummaryCard(
                          education: education,
                          onEdit: () => setState(() {
                            _editing = education;
                            _showForm = true;
                          }),
                          onDelete: () => _confirmDelete(education),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (!_showForm && state.educations.length < 5)
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _editing = null;
                              _showForm = true;
                            }),
                            icon: const Icon(Icons.add_rounded, size: 20),
                            label: const Text('Thêm học vấn'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF6155F5),
                              side: const BorderSide(color: Color(0xFF6155F5)),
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
                        EducationFormCard(
                          key: ValueKey(_editing?.id ?? 'new'),
                          initial: _editing,
                          isSaving: state.status == EducationsStatus.saving,
                          onCancel: state.educations.isEmpty
                              ? null
                              : () => setState(() {
                                  _editing = null;
                                  _showForm = false;
                                }),
                          onSave: _save,
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Future<bool> _save(SaveEducationInput input) async {
    final saved = await ref
        .read(educationsControllerProvider.notifier)
        .save(id: _editing?.id, input: input);
    if (!mounted || !saved) return false;
    setState(() {
      _editing = null;
      _showForm = false;
    });
    _showMessage('Đã lưu thông tin học vấn.');
    return true;
  }

  Future<void> _confirmDelete(Education education) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa học vấn?'),
        content: Text('Bạn có chắc muốn xóa “${education.school}”?'),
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
        .read(educationsControllerProvider.notifier)
        .delete(education.id);
    if (!mounted || !deleted) return;
    if (ref.read(educationsControllerProvider).educations.isEmpty) {
      setState(() => _showForm = true);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EducationHeader extends StatelessWidget {
  const _EducationHeader();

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
                  'Học vấn',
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
          'Chia sẻ thông tin học tập để nhà tuyển dụng hiểu thêm về bạn.',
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
