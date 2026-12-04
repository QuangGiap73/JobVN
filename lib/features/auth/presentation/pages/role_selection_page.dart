import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class RoleSelectionPage extends ConsumerWidget {
  const RoleSelectionPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AuthScaffold(
    showBack: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthHeader(
          'Bạn muốn sử dụng JobVN để làm gì?',
          'Chọn một vai trò phù hợp. Bạn không thể đổi vai trò sau khi đăng ký.',
        ),
        const SizedBox(height: 28),
        _RoleCard(
          icon: Icons.work_outline_rounded,
          title: 'Tôi muốn tìm việc',
          subtitle: 'Khám phá việc làm gần bạn và gửi đơn ứng tuyển.',
          onTap: () => _select(context, ref, AccountRole.jobSeeker),
        ),
        const SizedBox(height: 14),
        _RoleCard(
          icon: Icons.storefront_outlined,
          title: 'Tôi muốn đăng tuyển',
          subtitle: 'Đăng tin và tìm ứng viên phù hợp cho công việc.',
          onTap: () => _select(context, ref, AccountRole.employer),
        ),
      ],
    ),
  );
  void _select(BuildContext context, WidgetRef ref, AccountRole role) {
    ref.read(registerControllerProvider.notifier).startEmailRegistration(role);
    context.push('/register');
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .75),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: const Color(0xFFEDE9FF),
              child: Icon(icon, color: const Color(0xFF6552F3)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF6E6E78),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}
