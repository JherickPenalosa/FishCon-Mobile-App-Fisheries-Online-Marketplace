/// Events that can generate a FishCon notification.
enum NotificationType {
  orderRequest,
  orderConfirmed,
  orderDeclined,
  orderCancelled,
  orderCompleted,
  catchQuestion,
  commentReply,
  privateMessage,
  newCatch,
}

/// The screen or content opened when a notification is selected.
enum NotificationDestination {
  order,
  catchListing,
  buyerRequest,
  conversation,
}

/// One notification belonging to a specific account.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.recipientId,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.destination,
    required this.targetId,
    this.relatedCommentId,
    this.isRead = false,
    this.simulatedSmsMessage,
    this.maskedSmsRecipient,
  });

  final String id;

  /// Only this account should see the notification.
  final String recipientId;

  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;

  /// Describes where tapping the notification should navigate.
  final NotificationDestination destination;

  /// ID of the related order, catch, buyer request, or conversation.
  final String targetId;

  /// Optional comment ID for opening the relevant part of a thread.
  final String? relatedCommentId;

  final bool isRead;

  /// Demo message captured when the event is generated.
  ///
  /// This is only a preview. It does not send an SMS or confirm delivery.
  final String? simulatedSmsMessage;

  /// Masked recipient contact number, for example "*******4321".
  ///
  /// Supply an already masked value when generating the preview.
  final String? maskedSmsRecipient;

  bool get isUnread => !isRead;

  bool get isNewCatchAlert => type == NotificationType.newCatch;

  /// A preview requires both message text and a masked recipient.
  bool get hasSmsPreview =>
      (simulatedSmsMessage?.trim().isNotEmpty ?? false) &&
      (maskedSmsRecipient?.trim().isNotEmpty ?? false);

  bool get isOrderUpdate {
    switch (type) {
      case NotificationType.orderRequest:
      case NotificationType.orderConfirmed:
      case NotificationType.orderDeclined:
      case NotificationType.orderCancelled:
      case NotificationType.orderCompleted:
        return true;

      case NotificationType.catchQuestion:
      case NotificationType.commentReply:
      case NotificationType.privateMessage:
      case NotificationType.newCatch:
        return false;
    }
  }

  /// Returns an updated notification without changing its event details.
  AppNotification copyWith({
    bool? isRead,
  }) {
    return AppNotification(
      id: id,
      recipientId: recipientId,
      type: type,
      title: title,
      message: message,
      createdAt: createdAt,
      destination: destination,
      targetId: targetId,
      relatedCommentId: relatedCommentId,
      isRead: isRead ?? this.isRead,
      simulatedSmsMessage: simulatedSmsMessage,
      maskedSmsRecipient: maskedSmsRecipient,
    );
  }
}