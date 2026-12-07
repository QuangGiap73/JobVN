import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/notifications/presentation/providers/push_notification_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class JobVnApp extends ConsumerWidget {
  const JobVnApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushNotificationControllerProvider);
    return MaterialApp.router(
      title: 'Việc nhanh quanh đây',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
