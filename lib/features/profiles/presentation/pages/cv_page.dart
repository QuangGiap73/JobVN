import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../domain/cv.dart';
import '../providers/cv_provider.dart';
import '../state/cv_state.dart';
import '../widgets/cv_empty_state.dart';
import '../widgets/cv_item_card.dart';

class CvPage extends ConsumerWidget {
  const CvPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cvControllerProvider);
    ref.listen(cvControllerProvider, (previous, next) {
      if (next.status == CvStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _message(context, next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: state.status == CvStatus.loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6155F5)),
                )
              : RefreshIndicator(
                  color: const Color(0xFF6155F5),
                  onRefresh: ref.read(cvControllerProvider.notifier).load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(10, 24, 10, 30),
                    children: [
                      const _CvHeader(),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'CV đã tải lên',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 18,
                                height: 1,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                          Text(
                            '${state.items.length}/5',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0x991A1A1A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      if (state.items.isEmpty)
                        CvEmptyState(
                          onUpload: () => context.push('/profile/cvs/upload'),
                        )
                      else ...[
                        for (final item in state.items) ...[
                          CvItemCard(
                            item: item,
                            onAction: (action) =>
                                _handleAction(context, ref, item, action),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (state.items.length < 5)
                          SizedBox(
                            height: 46,
                            child: FilledButton.icon(
                              onPressed: state.isBusy
                                  ? null
                                  : () => context.push('/profile/cvs/upload'),
                              icon: const Icon(Icons.ios_share_rounded),
                              label: const Text('Tải thêm CV'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF6155F5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  static Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    CvItem item,
    CvAction action,
  ) async {
    switch (action) {
      case CvAction.open:
        final uri = await ref
            .read(cvControllerProvider.notifier)
            .downloadUri(item.id);
        if (uri != null && context.mounted) {
          final opened = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          if (!opened && context.mounted) _message(context, 'Không thể mở CV.');
        }
      case CvAction.rename:
        if (!context.mounted) return;
        final name = await _nameDialog(context, item.name);
        if (name != null && context.mounted) {
          await ref.read(cvControllerProvider.notifier).rename(item.id, name);
        }
      case CvAction.delete:
        if (!context.mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xóa CV?'),
            content: const Text(
              'CV sẽ bị xóa khỏi thư viện. Những đơn đã gửi trước đó không bị ảnh hưởng.',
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
        if (confirmed == true && context.mounted) {
          await ref.read(cvControllerProvider.notifier).delete(item.id);
        }
    }
  }

  static Future<String?> _nameDialog(
    BuildContext context,
    String initial,
  ) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tên CV'),
        content: TextField(
          controller: controller,
          maxLength: 100,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nhập tên CV'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(context, name);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  static void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _CvHeader extends StatelessWidget {
  const _CvHeader();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        onTap: context.pop,
        child: Transform.translate(
          offset: const Offset(-5, 0),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chevron_left_rounded, size: 30, weight: 700),
              Text(
                'CV của tôi',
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
      const SizedBox(height: 7),
      const Text(
        'Tải lên CV có sẵn để bổ sung thông tin về bản thân. Bạn vẫn có thể ứng tuyển nếu chưa có CV.',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          height: 1.15,
          fontWeight: FontWeight.w500,
          color: Color(0x991A1A1A),
        ),
      ),
    ],
  );
}
