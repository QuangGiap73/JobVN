import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../providers/contact_information_provider.dart';
import '../state/contact_information_state.dart';
import '../widgets/contact_information_card.dart';

class ContactInformationPage extends ConsumerStatefulWidget {
  const ContactInformationPage({super.key});

  @override
  ConsumerState<ContactInformationPage> createState() =>
      _ContactInformationPageState();
}

class _ContactInformationPageState
    extends ConsumerState<ContactInformationPage> {
  late final TextEditingController _phoneController;
  late final TextEditingController _zaloController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(contactInformationControllerProvider);
    _phoneController = TextEditingController(text: initial.phone);
    _zaloController = TextEditingController(text: initial.zalo);
    _emailController = TextEditingController(text: initial.contactEmail);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _zaloController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactInformationControllerProvider);
    final controller = ref.read(contactInformationControllerProvider.notifier);

    ref.listen(contactInformationControllerProvider, (previous, next) {
      if (next.status == ContactInformationStatus.failure &&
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ContactHeader(onBack: context.pop),
                const SizedBox(height: 12),
                ContactInformationCard(
                  phoneController: _phoneController,
                  zaloController: _zaloController,
                  emailController: _emailController,
                  onPhoneChanged: controller.phoneChanged,
                  onZaloChanged: controller.zaloChanged,
                  onEmailChanged: controller.emailChanged,
                  sharePhone: state.sharePhone,
                  shareZalo: state.shareZalo,
                  shareEmail: state.shareEmail,
                  onTogglePhone: controller.togglePhoneSharing,
                  onToggleZalo: controller.toggleZaloSharing,
                  onToggleEmail: controller.toggleEmailSharing,
                ),
                const SizedBox(height: 11),
                const SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: Text(
                    'Chỉ những thông tin bạn lựa chọn mới được đưa vào hồ sơ chia sẻ khi ứng tuyển. Hãy kiểm tra trước khi gửi.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      color: Color(0xFF6155F5),
                    ),
                  ),
                ),
                const SizedBox(height: 17),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: state.isSubmitting ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6155F5),
                      disabledBackgroundColor: const Color(0x996155F5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: state.isSubmitting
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

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await ref
        .read(contactInformationControllerProvider.notifier)
        .submit();
    if (!mounted || !saved) return;
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Đã lưu thông tin liên hệ.')),
      );
  }
}

class _ContactHeader extends StatelessWidget {
  const _ContactHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        onTap: onBack,
        borderRadius: BorderRadius.circular(8),
        child: Transform.translate(
          offset: const Offset(-5, 0),
          child: SizedBox(
            height: 29,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.chevron_left_rounded,
                  size: 30,
                  weight: 700,
                  color: Color(0xFF1A1A1A),
                ),
                const Text(
                  'Thông tin liên hệ',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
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
          'Cập nhật thông tin để nhà tuyển dụng có thể liên hệ với bạn khi cần.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
            color: Color(0x991A1A1A),
          ),
        ),
      ),
    ],
  );
}
