import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseMessagingService {
  FirebaseMessagingService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  static const channelId = 'jobvn_notifications';
  static const _channel = AndroidNotificationChannel(
    channelId,
    'Thông báo JobVN',
    description: 'Cập nhật việc làm, ứng tuyển và tài khoản.',
    importance: Importance.high,
  );

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final StreamController<String> _localNotificationTaps =
      StreamController<String>.broadcast();

  // The backend currently targets FCM registration tokens rather than FIDs.
  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;
  Stream<RemoteMessage> get foregroundMessages => FirebaseMessaging.onMessage;
  Stream<RemoteMessage> get openedMessages =>
      FirebaseMessaging.onMessageOpenedApp;
  Stream<String> get localNotificationTaps => _localNotificationTaps.stream;

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final notificationId = response.payload;
        if (notificationId != null && notificationId.isNotEmpty) {
          _localNotificationTaps.add(notificationId);
        }
      },
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  Future<String?> requestPermissionAndGetToken() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return null;
    }
    // ignore: deprecated_member_use
    return _messaging.getToken();
  }

  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  Future<RemoteMessage?> getInitialMessage() => _messaging.getInitialMessage();

  Future<void> showForegroundMessage(RemoteMessage message) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final notification = message.notification;
    final title = notification?.title ?? message.data['title'];
    final body = notification?.body ?? message.data['body'];
    if (title == null && body == null) return;

    await _localNotifications.show(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      title: title?.toString(),
      body: body?.toString(),
      payload: message.data['notificationId']?.toString(),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Thông báo JobVN',
          channelDescription: 'Cập nhật việc làm, ứng tuyển và tài khoản.',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  void dispose() {
    unawaited(_localNotificationTaps.close());
  }
}
