import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../providers/auth_providers.dart';
import '../state/auth_states.dart';

class SessionGatePage extends ConsumerStatefulWidget {
  const SessionGatePage({super.key});

  @override
  ConsumerState<SessionGatePage> createState() => _SessionGatePageState();
}

class _SessionGatePageState extends ConsumerState<SessionGatePage> {
  bool _navigationScheduled = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final hasSeenOnboarding = ref.watch(hasSeenOnboardingProvider);
    if (session.status != SessionStatus.checking &&
        hasSeenOnboarding.hasValue &&
        !_navigationScheduled) {
      _navigationScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final destination = hasSeenOnboarding.requireValue
            ? session.status == SessionStatus.authenticated
                  ? '/home'
                  : '/login'
            : '/intro';
        context.go(destination);
      });
    }

    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: AppTabBackground(
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Color(0xFF6155F5),
            ),
          ),
        ),
      ),
    );
  }
}
