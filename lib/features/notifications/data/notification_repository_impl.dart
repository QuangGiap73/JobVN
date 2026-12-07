import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/notification_repository.dart';
import '../domain/notification_status.dart';
import '../domain/notification_models.dart';
import 'notification_mapper.dart';
import 'notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(
    this._remote,
    this._tokens, {
    this.accountId,
  });

  final NotificationRemoteDataSource _remote;
  final TokenStorage _tokens;
  final String? accountId;

  Future<String> _accessToken() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    return tokens.accessToken;
  }

  @override
  Future<NotificationStatus> getStatus() async {
    final json = await _remote.getStatus(await _accessToken(), accountId);
    return NotificationStatus(
      unreadCount: switch (json['unreadCount']) {
        num value => value.toInt(),
        _ => int.tryParse(json['unreadCount']?.toString() ?? '') ?? 0,
      },
      cursor: json['cursor']?.toString() ?? '',
    );
  }

  @override
  Future<NotificationPage> getNotifications({
    required int page,
    int limit = 20,
    NotificationServerFilter filter = NotificationServerFilter.all,
  }) async => NotificationMapper.page(
    await _remote.getNotifications(
      token: await _accessToken(),
      accountId: accountId,
      page: page,
      limit: limit,
      filter: filter.name,
    ),
  );

  @override
  Future<int> markRead(String id) async => NotificationMapper.integer(
    (await _remote.markRead(
      await _accessToken(),
      accountId,
      id,
    ))['unreadCount'],
  );

  @override
  Future<int> markAllRead() async => NotificationMapper.integer(
    (await _remote.markAllRead(await _accessToken(), accountId))['unreadCount'],
  );

  @override
  Future<NotificationTarget?> getTarget(String id) async =>
      NotificationMapper.target(
        await _remote.getTarget(await _accessToken(), accountId, id),
      );

  @override
  Future<void> registerFcmToken({
    required String fcmToken,
    required String platform,
  }) async => _remote.registerFcmToken(
    token: await _accessToken(),
    accountId: accountId,
    fcmToken: fcmToken,
    platform: platform,
  );

  @override
  Future<void> unregisterFcmToken(String fcmToken) async =>
      _remote.unregisterFcmToken(await _accessToken(), accountId, fcmToken);
}
