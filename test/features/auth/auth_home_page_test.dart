import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/auth/domain/auth_models.dart';
import 'package:job_vn/features/auth/presentation/pages/auth_home_page.dart';
import 'package:job_vn/features/auth/presentation/providers/auth_providers.dart';
import 'package:job_vn/features/auth/presentation/state/auth_states.dart';

void main() {
  testWidgets('updates the selected home tab when initialTab changes', (
    tester,
  ) async {
    Widget app(int tab) => ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(_TestSessionController.new),
      ],
      child: MaterialApp(home: AuthHomePage(initialTab: tab)),
    );

    await tester.pumpWidget(app(1));
    expect(find.text('Đã lưu'), findsWidgets);

    await tester.pumpWidget(app(3));
    await tester.pump();
    expect(find.text('Ứng tuyển'), findsWidgets);
  });
}

class _TestSessionController extends SessionController {
  @override
  SessionState build() => const SessionState(
    status: SessionStatus.authenticated,
    account: Account(
      id: 'test-user',
      email: 'test@example.com',
      fullName: 'Test User',
      role: AccountRole.employer,
      emailVerified: true,
      hasPassword: true,
      googleLinked: false,
    ),
  );
}
