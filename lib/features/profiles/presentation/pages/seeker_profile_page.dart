import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_icons.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/push_notification_provider.dart';
import '../providers/seeker_profile_provider.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_section.dart';

class SeekerProfilePage extends ConsumerWidget {
  const SeekerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final state = ref.watch(seekerProfileControllerProvider);
    final profile = state.profile;
    final fullName = profile?.fullName.trim().isNotEmpty == true
        ? profile!.fullName
        : session.account?.fullName ?? 'Người dùng';

    void comingSoon(String title) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('$title sẽ được triển khai tiếp.')),
        );
    }

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: const Color(0xFF6155F5),
        onRefresh: ref.read(seekerProfileControllerProvider.notifier).load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 124),
              sliver: SliverList.list(
                children: [
                  ProfileHeader(
                    fullName: fullName,
                    area: profile?.area ?? 'Chưa cập nhật khu vực',
                    avatarUrl: profile?.avatarUrl,
                    verified: session.account?.emailVerified == true,
                    onEdit: () => context.push('/profile/basic-information'),
                  ),
                  const SizedBox(height: 14),
                  ProfileMenuSection(
                    title: 'Hồ sơ của tôi',
                    items: [
                      ProfileMenuItemData(
                        icon: AppIcons.contact,
                        label: 'Thông tin liên hệ',
                        onTap: () =>
                            context.push('/profile/contact-information'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.skills,
                        label: 'Kỹ năng',
                        onTap: () => context.push('/profile/skills'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.experience,
                        label: 'Kinh nghiệm',
                        onTap: () => context.push('/profile/experiences'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.education,
                        label: 'Học vấn',
                        onTap: () => context.push('/profile/educations'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.availability,
                        label: 'Lịch rảnh',
                        onTap: () => context.push('/profile/availability'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.cv,
                        label: 'CV của tôi',
                        onTap: () => context.push('/profile/cvs'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ProfileMenuSection(
                    title: 'Quản lý tìm việc',
                    items: [
                      ProfileMenuItemData(
                        icon: AppIcons.appliedJobs,
                        label: 'Việc làm đã ứng tuyển',
                        onTap: () => comingSoon('Việc làm đã ứng tuyển'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.saved,
                        label: 'Việc làm đã lưu',
                        onTap: () => comingSoon('Việc làm đã lưu'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ProfileMenuSection(
                    title: 'Bảo mật',
                    items: [
                      ProfileMenuItemData(
                        icon: AppIcons.security,
                        label: session.account?.hasPassword == false
                            ? 'Thiết lập mật khẩu'
                            : 'Đổi mật khẩu',
                        onTap: session.account?.hasPassword == false
                            ? () => comingSoon('Thiết lập mật khẩu')
                            : () => context.push('/profile/change-password'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ProfileMenuSection(
                    title: 'Chính sách hỗ trợ',
                    items: [
                      ProfileMenuItemData(
                        icon: AppIcons.terms,
                        label: 'Điều khoản dịch vụ',
                        onTap: () => comingSoon('Điều khoản dịch vụ'),
                      ),
                      ProfileMenuItemData(
                        icon: AppIcons.rating,
                        label: 'Đánh giá ứng dụng',
                        onTap: () => comingSoon('Đánh giá ứng dụng'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 46,
                    child: FilledButton.icon(
                      onPressed: () => _logout(context, ref),
                      icon: const Icon(AppIcons.logout, size: 18),
                      label: const Text('Đăng xuất'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFE8E8),
                        foregroundColor: const Color(0xFFFF4848),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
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
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref
        .read(pushNotificationControllerProvider.notifier)
        .unregisterBeforeLogout();
    await ref.read(sessionControllerProvider.notifier).logout();
    if (context.mounted) context.go('/login');
  }
}
