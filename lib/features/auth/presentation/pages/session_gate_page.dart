import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_tab_background.dart';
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
    if (session.status != SessionStatus.checking && !_navigationScheduled) {
      _navigationScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.go(
          session.status == SessionStatus.authenticated ? '/home' : '/login',
        );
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
