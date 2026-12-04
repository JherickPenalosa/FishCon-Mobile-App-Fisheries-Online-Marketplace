/// Activities that can generate an in-app notification.
enum AppNotificationType {
  newCatch,
  reservationRequested,
  reservationConfirmed,
  reservationDeclined,
  reservationCancelled,
  reservationCompleted,
  newMessage,
  catchComment,
  commentReply,
}

/// Identifies the feature to open when a notification is selected.
enum NotificationTarget { catchListing, reservation, conversation }

extension AppNotificationTypeInfo on AppNotificationType {
  String get label => switch (this) {
    AppNotificationType.newCatch => 'New catch',
    AppNotificationType.reservationRequested => 'Reservation requested',
    AppNotificationType.reservationConfirmed => 'Reservation confirmed',
    AppNotificationType.reservationDeclined => 'Reservation declined',
    AppNotificationType.reservationCancelled => 'Reservation cancelled',
    AppNotificationType.reservationCompleted => 'Reservation completed',
    AppNotificationType.newMessage => 'New message',
    AppNotificationType.catchComment => 'New catch comment',
    AppNotificationType.commentReply => 'Comment reply',
  };

  NotificationTarget get target => switch (this) {
    AppNotificationType.newCatch ||
    AppNotificationType.catchComment ||
    AppNotificationType.commentReply => NotificationTarget.catchListing,
    AppNotificationType.reservationRequested ||
    AppNotificationType.reservationConfirmed ||
    AppNotificationType.reservationDeclined ||
    AppNotificationType.reservationCancelled ||
    AppNotificationType.reservationCompleted => NotificationTarget.reservation,
    AppNotificationType.newMessage => NotificationTarget.conversation,
  };
}

/// Immutable, account-scoped in-app notification.
///
/// Providers are responsible for event creation, recipient authorization,
/// unique IDs, and storage. Screens must recheck access to the target.
class AppNotification {
  AppNotification({
    required String id,
    required String recipientId,
    required this.type,
    required String title,
    required String message,
    required String targetId,
    required this.createdAt,
    this.readAt,
  }) : id = id.trim(),
       recipientId = recipientId.trim(),
       title = title.trim(),
       message = message.trim(),
       targetId = targetId.trim() {
    final fields = <String, String>{
      'id': this.id,
      'recipientId': this.recipientId,
      'title': this.title,
      'message': this.message,
      'targetId': this.targetId,
    };

    for (final entry in fields.entries) {
      if (entry.value.isEmpty) {
        throw ArgumentError.value(entry.value, entry.key, 'Cannot be empty.');
      }
    }

    final readTime = readAt;
    if (readTime != null && readTime.isBefore(createdAt)) {
      throw ArgumentError('Read time cannot precede creation time.');
    }
  }

  // ==========================================================
  // NOTIFICATION INFORMATION
  // ==========================================================

  final String id;
  final String recipientId;
  final AppNotificationType type;
  final String title;
  final String message;

  /// Listing ID (including comment events), reservation ID, or other
  /// participant's account ID,
  /// depending on [target]. This does not grant access to the target.
  final String targetId;
  final DateTime createdAt;
  final DateTime? readAt;

  // ==========================================================
  // STATUS AND NAVIGATION
  // ==========================================================

  bool get isRead => readAt != null;
  bool get isUnread => readAt == null;
  NotificationTarget get target => type.target;
  String get typeLabel => type.label;

  /// Discussion events use the listing ID as their target. The navigation
  /// handler can open the discussion rather than the standard catch details.
  bool get isDiscussionEvent =>
      type == AppNotificationType.catchComment ||
      type == AppNotificationType.commentReply;

  bool belongsTo(String userId) => recipientId == userId;

  /// Preserves the first read time and returns a new immutable record.
  /// The caller must first verify ownership of the notification.
  AppNotification markAsRead({DateTime? at}) {
    if (isRead) return this;

    final now = at ?? DateTime.now();
    // A device clock adjustment must not create an invalid read timestamp.
    final readTime = now.isBefore(createdAt) ? createdAt : now;

    return AppNotification(
      id: id,
      recipientId: recipientId,
      type: type,
      title: title,
      message: message,
      targetId: targetId,
      createdAt: createdAt,
      readAt: readTime,
    );
  }

  // ==========================================================
  // JSON SERIALIZATION
  // ==========================================================

  Map<String, dynamic> toJson() => {
    'id': id,
    'recipientId': recipientId,
    'type': type.name,
    'title': title,
    'message': message,
    'targetId': targetId,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'readAt': readAt?.toUtc().toIso8601String(),
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final readTime = json['readAt'] as String?;

    return AppNotification(
      id: json['id'] as String,
      recipientId: json['recipientId'] as String,
      type: AppNotificationType.values.byName(json['type'] as String),
      title: json['title'] as String,
      message: json['message'] as String,
      targetId: json['targetId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      readAt: readTime == null ? null : DateTime.parse(readTime),
    );
  }
}
