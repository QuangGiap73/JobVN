import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/state/auth_states.dart';
import '../../data/firebase_messaging_service.dart';
import '../../domain/notification_models.dart';
import 'notification_status_provider.dart';

final firebaseMessagingServiceProvider = Provider<FirebaseMessagingService>((
  ref,
) {
  final service = FirebaseMessagingService();
  ref.onDispose(service.dispose);
  return service;
});

final pushNotificationControllerProvider =
    NotifierProvider<PushNotificationController, bool>(
      PushNotificationController.new,
    );

class PushNotificationController extends Notifier<bool> {
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _serviceReady = false;
  bool _wasAuthenticated = false;
  String? _pendingNotificationId;

  @override
  bool build() {
    final service = ref.watch(firebaseMessagingServiceProvider);
    _subscriptions
      ..add(service.tokenRefreshes.listen(_registerFcmToken))
      ..add(service.foregroundMessages.listen(_onForegroundMessage))
      ..add(service.openedMessages.listen(_onOpenedMessage))
      ..add(service.localNotificationTaps.listen(_openNotification));

    ref.listen<SessionState>(sessionControllerProvider, (_, next) {
      unawaited(_syncSession(next));
    });
    ref.onDispose(() {
      for (final subscription in _subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    Future.microtask(_initialize);
    return false;
  }

  Future<void> _initialize() async {
    try {
      final service = ref.read(firebaseMessagingServiceProvider);
      await service.initialize();
      _serviceReady = true;
      if (!ref.mounted) return;

      final initialMessage = await service.getInitialMessage();
      if (initialMessage != null) _onOpenedMessage(initialMessage);
      await _syncSession(ref.read(sessionControllerProvider));
    } catch (error, stackTrace) {
      debugPrint('Không thể khởi tạo FCM: $error\n$stackTrace');
    }
  }

  Future<void> _syncSession(SessionState session) async {
    if (!_serviceReady || session.status == SessionStatus.checking) return;
    final authenticated = session.status == SessionStatus.authenticated;
    if (authenticated) {
      _wasAuthenticated = true;
      try {
        final token = await ref
            .read(firebaseMessagingServiceProvider)
            .requestPermissionAndGetToken();
        if (token != null && token.isNotEmpty) {
          await _registerFcmToken(token);
        }
        if (_pendingNotificationId case final id?) {
          _pendingNotificationId = null;
          await _openNotification(id);
        }
      } catch (error) {
        debugPrint('Không thể đăng ký nhận thông báo: $error');
      }
      return;
    }

    if (_wasAuthenticated) {
      _wasAuthenticated = false;
      try {
        await ref.read(firebaseMessagingServiceProvider).deleteToken();
      } catch (error) {
        debugPrint('Không thể hủy đăng ký nhận thông báo: $error');
      }
    }
  }

  Future<void> _registerFcmToken(String fcmToken) async {
    debugPrint('Đã nhận FCM token của thiết bị.');
    if (ref.read(sessionControllerProvider).status !=
        SessionStatus.authenticated) {
      return;
    }
    try {
      await ref
          .read(notificationRepositoryProvider)
          .registerFcmToken(fcmToken: fcmToken, platform: _platformName);
      debugPrint('Backend đã đăng ký FCM token thành công.');
      if (ref.mounted) state = true;
    } on AppException catch (error) {
      debugPrint(
        'Backend chưa nhận FCM token: ${error.message}; '
        'details=${error.details}',
      );
    } catch (error) {
      debugPrint('Backend chưa nhận FCM token: $error');
    }
  }

  Future<void> unregisterBeforeLogout() async {
    final service = ref.read(firebaseMessagingServiceProvider);
    try {
      final token = await service.getToken();
      if (token != null && token.isNotEmpty) {
        await ref
            .read(notificationRepositoryProvider)
            .unregisterFcmToken(token);
      }
    } catch (error) {
      debugPrint('Backend chưa gỡ được FCM token khi đăng xuất: $error');
    }
    try {
      await service.deleteToken();
    } catch (error) {
      debugPrint('Firebase chưa xóa được FCM token khi đăng xuất: $error');
    }
    _wasAuthenticated = false;
    if (ref.mounted) state = false;
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    debugPrint('Đã nhận FCM message: ${message.messageId ?? 'không có id'}');
    ref
      ..invalidate(notificationUnreadCountProvider)
      ..invalidate(notificationsControllerProvider);
    await ref
        .read(firebaseMessagingServiceProvider)
        .showForegroundMessage(message);
  }

  void _onOpenedMessage(RemoteMessage message) {
    final notificationId = message.data['notificationId']?.toString();
    if (notificationId != null && notificationId.isNotEmpty) {
      unawaited(_openNotification(notificationId));
    }
  }

  Future<void> _openNotification(String notificationId) async {
    if (ref.read(sessionControllerProvider).status !=
        SessionStatus.authenticated) {
      _pendingNotificationId = notificationId;
      return;
    }

    final repository = ref.read(notificationRepositoryProvider);
    try {
      await repository.markRead(notificationId);
    } catch (_) {
      // The target can still be opened when the item was already read.
    }
    ref.invalidate(notificationUnreadCountProvider);

    try {
      final target = await repository.getTarget(notificationId);
      if (target == null) {
        appRouter.go('/notifications');
        return;
      }
      switch (target.kind) {
        case NotificationTargetKind.job || NotificationTargetKind.employerJob:
          await appRouter.push('/jobs/${target.id}');
          return;
        case NotificationTargetKind.seekerApplication ||
            NotificationTargetKind.employerApplication:
          await appRouter.push('/applications/${target.id}');
          return;
        case NotificationTargetKind.account:
          appRouter.go('/home');
          return;
        default:
          appRouter.go('/notifications');
          return;
      }
    } catch (error) {
      debugPrint('Không thể mở thông báo $notificationId: $error');
      appRouter.go('/notifications');
    }
  }

  String get _platformName => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => 'other',
  };
}
