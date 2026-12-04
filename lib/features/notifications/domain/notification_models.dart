enum NotificationType {
  jobReviewResult('JOB_REVIEW_RESULT'),
  jobImportantChange('JOB_IMPORTANT_CHANGE'),
  jobClosed('JOB_CLOSED'),
  jobExpired('JOB_EXPIRED'),
  applicationReceived('APPLICATION_RECEIVED'),
  paymentResult('PAYMENT_RESULT'),
  paymentFulfilled('PAYMENT_FULFILLED'),
  paymentReconciliation('PAYMENT_RECONCILIATION'),
  promotionExpired('PROMOTION_EXPIRED'),
  accountModerated('ACCOUNT_MODERATED'),
  followedEmployerJob('FOLLOWED_EMPLOYER_JOB'),
  reportResult('REPORT_RESULT'),
  jobHidden('JOB_HIDDEN'),
  jobRestored('JOB_RESTORED'),
  unknown('UNKNOWN');

  const NotificationType(this.apiValue);
  final String apiValue;

  static NotificationType fromApi(String? value) => values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => unknown,
  );
}

enum NotificationCategory { all, unread, jobs, applications, system }

enum NotificationServerFilter { all, unread }

enum NotificationTargetKind {
  job('JOB'),
  employerJob('EMPLOYER_JOB'),
  employerApplication('EMPLOYER_APPLICATION'),
  seekerApplication('SEEKER_APPLICATION'),
  payment('PAYMENT'),
  report('REPORT'),
  account('ACCOUNT'),
  unknown('UNKNOWN');

  const NotificationTargetKind(this.apiValue);
  final String apiValue;

  static NotificationTargetKind fromApi(String? value) => values.firstWhere(
    (item) => item.apiValue == value,
    orElse: () => unknown,
  );
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  NotificationCategory get category => switch (type) {
    NotificationType.applicationReceived => NotificationCategory.applications,
    NotificationType.accountModerated ||
    NotificationType.reportResult ||
    NotificationType.paymentResult ||
    NotificationType.paymentFulfilled ||
    NotificationType.paymentReconciliation ||
    NotificationType.unknown => NotificationCategory.system,
    _ => NotificationCategory.jobs,
  };

  AppNotification copyWith({DateTime? readAt}) => AppNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
  );
}

class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.unreadCount,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final int total;
  final int page;
  final int totalPages;
}

class NotificationTarget {
  const NotificationTarget({
    required this.kind,
    required this.id,
    this.reportResult,
  });

  final NotificationTargetKind kind;
  final String id;
  final String? reportResult;
}
