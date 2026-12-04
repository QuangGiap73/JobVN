import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/notifications/data/notification_mapper.dart';
import 'package:job_vn/features/notifications/domain/notification_models.dart';
import 'package:job_vn/features/notifications/presentation/state/notifications_state.dart';

void main() {
  test('maps notification page and read state from API response', () {
    final result = NotificationMapper.page({
      'unreadCount': 1,
      'total': 1,
      'page': 1,
      'totalPages': 1,
      'items': [
        {
          'id': 'notification-1',
          'type': 'FOLLOWED_EMPLOYER_JOB',
          'title': 'Việc làm mới',
          'message': 'Có công việc phù hợp với bạn.',
          'createdAt': '2026-12-03T08:00:00.000Z',
          'readAt': null,
        },
      ],
    });

    expect(result.unreadCount, 1);
    expect(result.items.single.id, 'notification-1');
    expect(result.items.single.type, NotificationType.followedEmployerJob);
    expect(result.items.single.isUnread, isTrue);
  });

  test('maps target and filters local notification categories', () {
    final target = NotificationMapper.target({
      'target': {'kind': 'SEEKER_APPLICATION', 'id': 'application-1'},
      'reportResult': null,
    });
    final application = AppNotification(
      id: '1',
      type: NotificationType.applicationReceived,
      title: 'Đơn mới',
      message: 'Bạn có một đơn mới.',
      createdAt: DateTime(2026, 12, 3),
    );
    final job = AppNotification(
      id: '2',
      type: NotificationType.jobImportantChange,
      title: 'Tin thay đổi',
      message: 'Tin đã được cập nhật.',
      createdAt: DateTime(2026, 12, 3),
    );
    final state = NotificationsState(
      items: [application, job],
      category: NotificationCategory.applications,
    );

    expect(target?.kind, NotificationTargetKind.seekerApplication);
    expect(target?.id, 'application-1');
    expect(state.visibleItems, [application]);
  });
}
