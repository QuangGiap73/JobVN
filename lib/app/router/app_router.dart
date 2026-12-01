import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/auth_home_page.dart';
import '../../features/auth/presentation/pages/forgot_password_otp_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/profiles/presentation/pages/career_stage_page.dart';
import '../../features/profiles/presentation/pages/contact_information_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (_, _) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/forgot-password/verify',
      builder: (_, _) => const ForgotPasswordOtpPage(),
    ),
    GoRoute(
      path: '/forgot-password/reset',
      builder: (_, _) => const ResetPasswordPage(),
    ),
    GoRoute(path: '/select-role', builder: (_, _) => const RoleSelectionPage()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
    GoRoute(path: '/verify-email', builder: (_, _) => const VerifyEmailPage()),
    GoRoute(path: '/home', builder: (_, _) => const AuthHomePage()),
    GoRoute(
      path: '/profile/contact-information',
      builder: (_, _) => const ContactInformationPage(),
    ),
    GoRoute(
      path: '/onboarding/career-stage',
      builder: (_, _) => const CareerStagePage(),
    ),
  ],
  errorBuilder: (_, state) =>
      Scaffold(body: Center(child: Text('Không tìm thấy trang: ${state.uri}'))),
);
