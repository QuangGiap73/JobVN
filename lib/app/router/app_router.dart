import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/auth_home_page.dart';
import '../../features/auth/presentation/pages/forgot_password_otp_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/session_gate_page.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/setup_password_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/profiles/presentation/pages/career_stage_page.dart';
import '../../features/profiles/presentation/pages/availability_page.dart';
import '../../features/profiles/presentation/pages/contact_information_page.dart';
import '../../features/profiles/presentation/pages/basic_information_page.dart';
import '../../features/profiles/presentation/pages/cv_page.dart';
import '../../features/profiles/presentation/pages/cv_upload_page.dart';
import '../../features/profiles/presentation/pages/educations_page.dart';
import '../../features/profiles/presentation/pages/experiences_page.dart';
import '../../features/profiles/presentation/pages/public_employer_page.dart';
import '../../features/profiles/presentation/pages/skills_page.dart';
import '../../features/applications/presentation/pages/apply_job_page.dart';
import '../../features/applications/presentation/pages/application_detail_page.dart';
import '../../features/applications/presentation/pages/edit_application_page.dart';
import '../../features/jobs/presentation/pages/job_detail_page.dart';
import '../../features/saved_jobs/presentation/pages/saved_jobs_filter_page.dart';
import '../../features/saved_jobs/presentation/state/saved_jobs_state.dart';
import '../../features/discovery/presentation/pages/job_search_page.dart';
import '../../features/job_map/presentation/pages/job_map_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SessionGatePage()),
    GoRoute(path: '/intro', builder: (_, _) => const OnboardingPage()),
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
    GoRoute(
      path: '/home',
      builder: (_, state) => AuthHomePage(
        initialTab: int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
      ),
    ),
    GoRoute(
      path: '/notifications',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const NotificationsPage()),
    ),
    GoRoute(
      path: '/jobs/search',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const JobSearchPage()),
    ),
    GoRoute(
      path: '/jobs/map',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const JobMapPage()),
    ),
    GoRoute(
      path: '/jobs/:id',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: JobDetailPage(jobId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/jobs/:id/apply',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: ApplyJobPage(jobId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/employers/:id',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: PublicEmployerPage(employerId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/applications/:id',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: ApplicationDetailPage(
          applicationId: state.pathParameters['id']!,
        ),
      ),
    ),
    GoRoute(
      path: '/applications/:id/edit',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: EditApplicationPage(applicationId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/saved-jobs/filter',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: SavedJobsFilterPage(
          initial: state.extra is SavedJobsFilter
              ? state.extra! as SavedJobsFilter
              : const SavedJobsFilter(),
        ),
      ),
    ),
    GoRoute(
      path: '/profile/change-password',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const ChangePasswordPage()),
    ),
    GoRoute(
      path: '/profile/setup-password',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const SetupPasswordPage()),
    ),
    GoRoute(
      path: '/profile/basic-information',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const BasicInformationPage()),
    ),
    GoRoute(
      path: '/profile/contact-information',
      pageBuilder: (_, state) => _profileSlidePage(
        state: state,
        child: const ContactInformationPage(),
      ),
    ),
    GoRoute(
      path: '/profile/skills',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const SkillsPage()),
    ),
    GoRoute(
      path: '/profile/experiences',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const ExperiencesPage()),
    ),
    GoRoute(
      path: '/profile/educations',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const EducationsPage()),
    ),
    GoRoute(
      path: '/profile/availability',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const AvailabilityPage()),
    ),
    GoRoute(
      path: '/profile/cvs',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const CvPage()),
    ),
    GoRoute(
      path: '/profile/cvs/upload',
      pageBuilder: (_, state) =>
          _profileSlidePage(state: state, child: const CvUploadPage()),
    ),
    GoRoute(
      path: '/onboarding/career-stage',
      builder: (_, _) => const CareerStagePage(),
    ),
  ],
  errorBuilder: (_, state) =>
      Scaffold(body: Center(child: Text('Không tìm thấy trang: ${state.uri}'))),
);

CustomTransitionPage<void> _profileSlidePage({
  required GoRouterState state,
  required Widget child,
}) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 600),
  reverseTransitionDuration: const Duration(milliseconds: 520),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      CupertinoPageTransition(
        primaryRouteAnimation: CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubic,
          reverseCurve: Curves.easeInOutCubic,
        ),
        secondaryRouteAnimation: CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeInOutCubic,
          reverseCurve: Curves.easeInOutCubic,
        ),
        linearTransition: false,
        child: child,
      ),
);
