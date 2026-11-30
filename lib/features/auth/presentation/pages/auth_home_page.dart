import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';

class AuthHomePage extends ConsumerWidget {
  const AuthHomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(sessionControllerProvider).account;
    return Scaffold(
      appBar: AppBar(
        title: const Text('JobVN'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: () async {
              await ref.read(sessionControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF6552F3),
                size: 70,
              ),
              const SizedBox(height: 18),
              Text(
                'Xin chào, ${account?.fullName ?? 'bạn'}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                account?.role == AccountRole.employer
                    ? 'Tài khoản Người thuê'
                    : 'Tài khoản Người tìm việc',
              ),
              const SizedBox(height: 8),
              const Text(
                'Đăng nhập thành công. Trang chủ nghiệp vụ sẽ được xây dựng ở module tiếp theo.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
