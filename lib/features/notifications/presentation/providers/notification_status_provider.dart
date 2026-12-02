import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/notification_remote_data_source.dart';
import '../../data/notification_repository_impl.dart';
import '../../domain/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepositoryImpl(
    NotificationRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final notificationUnreadCountProvider = FutureProvider.autoDispose<int>((ref) {
  final cache = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 1), cache.close);
  ref.onDispose(timer.cancel);
  return ref
      .watch(notificationRepositoryProvider)
      .getStatus()
      .then((status) => status.unreadCount);
});
