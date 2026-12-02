import '../../../core/error/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/notification_repository.dart';
import '../domain/notification_status.dart';
import 'notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._remote, this._tokens);

  final NotificationRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<NotificationStatus> getStatus() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      throw const AppException(message: 'Phiên đăng nhập đã hết hạn.');
    }
    final json = await _remote.getStatus(tokens.accessToken);
    return NotificationStatus(
      unreadCount: switch (json['unreadCount']) {
        num value => value.toInt(),
        _ => int.tryParse(json['unreadCount']?.toString() ?? '') ?? 0,
      },
      cursor: json['cursor']?.toString() ?? '',
    );
  }
}
