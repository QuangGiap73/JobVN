import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    if (state.role == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/select-role');
      });
    }
    return AuthScaffold(
      contentTopPadding: 36,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            'Đăng ký',
            'Tạo tài khoản để bắt đầu sử dụng ứng dụng',
          ),
          const SizedBox(height: 20),
          FormError(state.errorMessage),
          const FieldLabel('Họ và tên', required: true),
          TextFormField(
            key: const Key('register_name'),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: controller.fullNameChanged,
            decoration: const InputDecoration(hintText: 'Nhập họ và tên'),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Ngày sinh', required: true),
          InkWell(
            onTap: () => _pickDate(context, controller),
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Text(
                state.dateOfBirth == null
                    ? 'DD/MM/YYYY'
                    : _displayDate(state.dateOfBirth!),
                style: TextStyle(
                  color: state.dateOfBirth == null
                      ? const Color(0xFF9999A2)
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Email', required: true),
          TextFormField(
            key: const Key('register_email'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            onChanged: controller.emailChanged,
            decoration: const InputDecoration(hintText: 'abc@gmail.com'),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Mật khẩu', required: true),
          const Text(
            'Tối thiểu 8 ký tự, tối đa 64 ký tự; có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.25,
              color: Color(0xFF676771),
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            key: const Key('register_password'),
            obscureText: state.obscurePassword,
            onChanged: controller.passwordChanged,
            decoration: InputDecoration(
              hintText: 'Tạo mật khẩu',
              suffixIcon: IconButton(
                onPressed: controller.togglePassword,
                icon: Icon(
                  state.obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 16.67,
                  color: const Color(0x991A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('register_confirmation'),
            obscureText: state.obscureConfirmation,
            onChanged: controller.confirmationChanged,
            decoration: InputDecoration(
              hintText: 'Nhập lại mật khẩu',
              suffixIcon: IconButton(
                onPressed: controller.toggleConfirmation,
                icon: Icon(
                  state.obscureConfirmation
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 16.67,
                  color: const Color(0x991A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: state.acceptTerms,
                  onChanged: state.isLoading
                      ? null
                      : (value) => controller.termsChanged(value ?? false),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  side: const BorderSide(color: Color(0xFF77777F)),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Tôi chấp nhận ',
                    children: [
                      TextSpan(
                        text: 'Điều khoản sử dụng',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                      TextSpan(text: ' và '),
                      TextSpan(
                        text: 'Chính sách\nvề quyền riêng tư.',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                    color: Color(0xFF66666E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Tham gia miễn phí',
            loading: state.isLoading,
            onPressed: () => _submit(context, ref),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: AuthDivider(),
          ),
          GoogleButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Cần cấu hình Google Client ID để sử dụng đăng ký Google.',
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Đã có tài khoản? ',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1,
                  color: Color(0x991A1A1A),
                ),
              ),
              GestureDetector(
                onTap: () => context.go('/login'),
                child: const SkipInkLinkText('Đăng nhập'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    RegisterController controller,
  ) async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      helpText: 'Chọn ngày sinh',
    );
    if (value != null) controller.dateChanged(value);
  }

  String _displayDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(registerControllerProvider.notifier).submit();
    if (!context.mounted || result == null) return;
    if (result.status == AuthStatus.emailVerificationRequired) {
      ref
          .read(verificationControllerProvider.notifier)
          .configure(
            email: ref.read(registerControllerProvider).email.trim(),
            token: result.verificationToken,
            otpSent: result.otpSent,
          );
      context.push('/verify-email');
    } else if (result.status == AuthStatus.authenticated) {
      context.go('/home');
    }
  }
}
