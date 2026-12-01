import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../../shared/widgets/app_tab_background.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';

class AuthHomePage extends ConsumerStatefulWidget {
  const AuthHomePage({super.key});

  @override
  ConsumerState<AuthHomePage> createState() => _AuthHomePageState();
}

class _AuthHomePageState extends ConsumerState<AuthHomePage> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(sessionControllerProvider).account;
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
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
      body: AppTabBackground(
        child: Center(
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
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentTab,
        onTap: (index) => setState(() => _currentTab = index),
      ),
    );
  }
}
