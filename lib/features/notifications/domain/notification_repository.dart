import 'notification_status.dart';
import 'notification_models.dart';

abstract interface class NotificationRepository {
  Future<NotificationStatus> getStatus();
  Future<NotificationPage> getNotifications({
    required int page,
    int limit = 20,
    NotificationServerFilter filter = NotificationServerFilter.all,
  });
  Future<int> markRead(String id);
  Future<int> markAllRead();
  Future<NotificationTarget?> getTarget(String id);
}
