import '../domain/notification_models.dart';

class NotificationMapper {
  const NotificationMapper._();

  static AppNotification item(Map<String, dynamic> json) => AppNotification(
    id: json['id']?.toString() ?? '',
    type: NotificationType.fromApi(json['type']?.toString()),
    title: json['title']?.toString() ?? '',
    message: json['message']?.toString() ?? '',
    createdAt:
        DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
    readAt: DateTime.tryParse(json['readAt']?.toString() ?? '')?.toLocal(),
  );

  static NotificationPage page(Map<String, dynamic> json) => NotificationPage(
    items: switch (json['items']) {
      final List values =>
        values
            .whereType<Map>()
            .map((value) => item(Map<String, dynamic>.from(value)))
            .where((value) => value.id.isNotEmpty)
            .toList(growable: false),
      _ => const [],
    },
    unreadCount: _integer(json['unreadCount']),
    total: _integer(json['total']),
    page: _integer(json['page'], fallback: 1),
    totalPages: _integer(json['totalPages'], fallback: 1),
  );

  static NotificationTarget? target(Map<String, dynamic> json) {
    final raw = json['target'];
    if (raw is! Map) return null;
    final target = Map<String, dynamic>.from(raw);
    final id = target['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    return NotificationTarget(
      kind: NotificationTargetKind.fromApi(target['kind']?.toString()),
      id: id,
      reportResult: json['reportResult']?.toString(),
    );
  }

  static int integer(Object? value, {int fallback = 0}) =>
      _integer(value, fallback: fallback);

  static int _integer(Object? value, {int fallback = 0}) => switch (value) {
    final num number => number.toInt(),
    _ => int.tryParse(value?.toString() ?? '') ?? fallback,
  };
}
