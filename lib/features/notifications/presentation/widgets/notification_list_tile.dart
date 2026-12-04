import 'package:flutter/material.dart';

import '../../domain/notification_models.dart';

class NotificationListTile extends StatelessWidget {
  const NotificationListTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: notification.isUnread
        ? const Color(0x12_6155F5)
        : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NotificationIcon(type: notification.type),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            height: 1.2,
                            fontWeight: notification.isUnread
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                      if (notification.isUnread) ...[
                        const SizedBox(width: 7),
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xFF6155F5),
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox.square(dimension: 8),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w400,
                      color: Color(0xB31A1A1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    notificationRelativeTime(notification.createdAt),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      height: 1,
                      color: Color(0x801A1A1A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({required this.type});
  final NotificationType type;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (type) {
      NotificationType.applicationReceived => (
        Icons.assignment_turned_in_outlined,
        const Color(0xFF6155F5),
      ),
      NotificationType.paymentResult ||
      NotificationType.paymentFulfilled ||
      NotificationType.paymentReconciliation => (
        Icons.account_balance_wallet_outlined,
        const Color(0xFF13A765),
      ),
      NotificationType.accountModerated || NotificationType.reportResult => (
        Icons.shield_outlined,
        const Color(0xFFF35B5B),
      ),
      _ => (Icons.work_outline_rounded, const Color(0xFF6155F5)),
    };
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x121A1A1A)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: 24),
    );
  }
}

String notificationRelativeTime(DateTime value) {
  final difference = DateTime.now().difference(value);
  if (difference.isNegative || difference.inMinutes < 1) return 'Vừa xong';
  if (difference.inMinutes < 60) {
    return 'Khoảng ${difference.inMinutes} phút trước';
  }
  if (difference.inHours < 24) return 'Khoảng ${difference.inHours} giờ trước';
  if (difference.inDays < 7) return 'Khoảng ${difference.inDays} ngày trước';
  return '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';
}
