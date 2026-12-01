import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../providers/change_password_provider.dart';
import '../state/change_password_state.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordControllerProvider);
    final notifier = ref.read(changePasswordControllerProvider.notifier);
    ref.listen(changePasswordControllerProvider, (previous, next) {
      if (next.status == ChangePasswordStatus.failure &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _message(next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _ChangePasswordHeader(),
                const SizedBox(height: 17),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                  decoration: BoxDecoration(
                    color: const Color(0x4DFFFFFF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x1A1A1A1A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PasswordField(
                        label: 'Mật khẩu hiện tại',
                        hint: 'Nhập mật khẩu hiện tại',
                        controller: _currentController,
                        obscureText: state.obscureCurrent,
                        onChanged: notifier.currentPasswordChanged,
                        onToggle: notifier.toggleCurrent,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      _PasswordField(
                        label: 'Mật khẩu mới',
                        hint: 'Nhập mật khẩu mới',
                        controller: _newController,
                        obscureText: state.obscureNew,
                        onChanged: notifier.newPasswordChanged,
                        onToggle: notifier.toggleNew,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      _PasswordField(
                        label: 'Xác nhận mật khẩu mới',
                        hint: 'Nhập lại mật khẩu mới',
                        controller: _confirmationController,
                        obscureText: state.obscureConfirmation,
                        onChanged: notifier.confirmationChanged,
                        onToggle: notifier.toggleConfirmation,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => state.isSubmitting ? null : _save(),
                      ),
                      const SizedBox(height: 9),
                      TextButton(
                        onPressed: state.isSubmitting
                            ? null
                            : () => context.push('/forgot-password'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 24),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: const Color(0xFF6155F5),
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF6155F5),
                          ),
                        ),
                        child: const Text('Quên mật khẩu?'),
                      ),
                      const SizedBox(height: 12),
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
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: state.isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Đổi mật khẩu',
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final success = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit();
    if (!mounted || !success) return;
    context.pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Đổi mật khẩu thành công.')));
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _ChangePasswordHeader extends StatelessWidget {
  const _ChangePasswordHeader();

  @override
  Widget build(BuildContext context) => InkWell(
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
              'Đổi mật khẩu',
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
  );
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.obscureText,
    required this.onChanged,
    required this.onToggle,
    required this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggle;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        TextSpan(
          text: label,
          children: const [
            TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFFF4848)),
            ),
          ],
        ),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          height: 1,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
        ),
      ),
      const SizedBox(height: 7),
      SizedBox(
        height: 45,
        child: TextField(
          controller: controller,
          obscureText: obscureText,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: textInputAction,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1,
            color: Color(0xFF1A1A1A),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1,
              color: Color(0x801A1A1A),
            ),
            filled: true,
            fillColor: const Color(0xB3FFFFFF),
            contentPadding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 17,
                color: const Color(0x991A1A1A),
              ),
            ),
            enabledBorder: _border(const Color(0x331A1A1A)),
            focusedBorder: _border(const Color(0xFF6155F5)),
          ),
        ),
      ),
    ],
  );

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color),
  );
}
