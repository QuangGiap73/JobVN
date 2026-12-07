import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../../shared/widgets/app_tab_background.dart';
import '../../../profiles/presentation/pages/seeker_profile_page.dart';
import '../../../home/presentation/pages/seeker_home_page.dart';
import '../../../saved_jobs/presentation/pages/saved_jobs_page.dart';
import '../../../applications/presentation/pages/my_applications_page.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';

class AuthHomePage extends ConsumerStatefulWidget {
  const AuthHomePage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<AuthHomePage> createState() => _AuthHomePageState();
}

class _AuthHomePageState extends ConsumerState<AuthHomePage> {
  late int _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab.clamp(0, 4);
  }

  @override
  void didUpdateWidget(covariant AuthHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _currentTab = widget.initialTab.clamp(0, 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(sessionControllerProvider).account;
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: AppTabBackground(
        child: switch (_currentTab) {
          0 when account?.role == AccountRole.jobSeeker =>
            const SeekerHomePage(),
          1 when account?.role == AccountRole.jobSeeker =>
            const SavedJobsPage(),
          3 when account?.role == AccountRole.jobSeeker =>
            const MyApplicationsPage(),
          4 when account?.role == AccountRole.jobSeeker =>
            const SeekerProfilePage(),
          _ => _TabPlaceholder(
            title: _tabTitle(_currentTab),
            accountName: account?.fullName,
          ),
        },
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentTab,
        onTap: (index) {
          if (index == 2 && account?.role == AccountRole.jobSeeker) {
            context.push('/jobs/map');
            return;
          }
          setState(() => _currentTab = index);
        },
      ),
    );
  }

  String _tabTitle(int index) => switch (index) {
    0 => 'Khám phá',
    1 => 'Đã lưu',
    2 => 'Tìm kiếm',
    3 => 'Ứng tuyển',
    _ => 'Cá nhân',
  };
}

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.title, this.accountName});

  final String title;
  final String? accountName;

  @override
  Widget build(BuildContext context) => SafeArea(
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
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text('Xin chào, ${accountName ?? 'bạn'}!'),
          ],
        ),
      ),
    ),
  );
}
