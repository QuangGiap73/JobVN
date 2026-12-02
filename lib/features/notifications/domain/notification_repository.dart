import 'notification_status.dart';

abstract interface class NotificationRepository {
  Future<NotificationStatus> getStatus();
}
