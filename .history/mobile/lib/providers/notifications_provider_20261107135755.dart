import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';

/// Manages account-specific notifications during the current session.
class NotificationsProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];

  int _nextNotificationNumber = 1;

  /// Returns the account's notifications, newest first.
  ///
  /// The returned list cannot be modified directly.
  List<AppNotification> notificationsFor(
    String userId, {
    bool unreadOnly = false,
  }) {
    final result = _notifications.where((notification) {
      return notification.recipientId == userId &&
          (!unreadOnly || notification.isUnread);
    }).toList();

    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return List<AppNotification>.unmodifiable(result);
  }

  int unreadCountFor(String userId) {
    return _notifications.where((notification) {
      return notification.recipientId == userId &&
          notification.isUnread;
    }).length;
  }

  /// Creates an alert for the account receiving the event.
  ///
  /// Notification history is stored regardless of banner preferences.
  ///
  /// Supply both [simulatedSmsMessage] and [smsContactNumber] to attach
  /// an SMS demo preview. Only a masked contact number is stored.
  /// This method does not send an SMS or confirm delivery.
  AppNotification addNotification({
    required String recipientId,
    required NotificationType type,
    required String title,
    required String message,
    required NotificationDestination destination,
    required String targetId,
    String? relatedCommentId,
    DateTime? createdAt,
    String? simulatedSmsMessage,
    String? smsContactNumber,
  }) {
    if (recipientId.trim().isEmpty || targetId.trim().isEmpty) {
      throw ArgumentError(
        'A recipient ID and related content ID are required.',
      );
    }

    final smsMessage = simulatedSmsMessage?.trim();
    final contactDigits = smsContactNumber?.replaceAll(
      RegExp(r'\D'),
      '',
    );

    final hasSmsMessage = smsMessage != null && smsMessage.isNotEmpty;
    final hasSmsContact = contactDigits != null && contactDigits.isNotEmpty;

    if (hasSmsMessage != hasSmsContact) {
      throw ArgumentError(
        'An SMS demo requires both a message and a contact number.',
      );
    }

    final notification = AppNotification(
      id: 'notification_${_nextNotificationNumber++}',
      recipientId: recipientId,
      type: type,
      title: title,
      message: message,
      createdAt: createdAt ?? DateTime.now(),
      destination: destination,
      targetId: targetId,
      relatedCommentId: relatedCommentId,
      simulatedSmsMessage: hasSmsMessage ? smsMessage : null,
      maskedSmsRecipient: contactDigits != null && contactDigits.isNotEmpty
          ? _maskContactNumber(contactDigits)
          : null,
    );

    _notifications.add(notification);
    notifyListeners();

    return notification;
  }

  /// Changes read status only when the notification belongs to this account.
  void setReadStatus({
    required String userId,
    required String notificationId,
    required bool isRead,
  }) {
    final index = _findIndex(
      userId: userId,
      notificationId: notificationId,
    );

    if (index == -1 || _notifications[index].isRead == isRead) {
      return;
    }

    _notifications[index] = _notifications[index].copyWith(
      isRead: isRead,
    );

    notifyListeners();
  }

  void markAllAsRead(String userId) {
    bool changed = false;

    for (int index = 0; index < _notifications.length; index++) {
      final notification = _notifications[index];

      if (notification.recipientId == userId &&
          notification.isUnread) {
        _notifications[index] = notification.copyWith(
          isRead: true,
        );
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  /// Returns the deleted alert so the screen can offer Undo.
  ///
  /// Related orders, posts, and messages are unaffected.
  AppNotification? deleteNotification({
    required String userId,
    required String notificationId,
  }) {
    final index = _findIndex(
      userId: userId,
      notificationId: notificationId,
    );

    if (index == -1) {
      return null;
    }

    final removed = _notifications.removeAt(index);
    notifyListeners();

    return removed;
  }

  /// Restores a deleted alert for the same account without duplicating it.
  void restoreNotification({
    required String userId,
    required AppNotification notification,
  }) {
    if (notification.recipientId != userId) {
      return;
    }

    final alreadyExists = _notifications.any(
      (entry) => entry.id == notification.id,
    );

    if (alreadyExists) {
      return;
    }

    _notifications.add(notification);
    notifyListeners();
  }

  /// Removes all alerts belonging to the selected account.
  ///
  /// The screen will ask for confirmation before calling this method.
  void clearAll(String userId) {
    final previousLength = _notifications.length;

    _notifications.removeWhere(
      (notification) => notification.recipientId == userId,
    );

    if (_notifications.length != previousLength) {
      notifyListeners();
    }
  }

  /// Keeps the last four digits visible for normal contact numbers.
  ///
  /// Short values are fully masked rather than exposed.
  String _maskContactNumber(String digits) {
    if (digits.length <= 4) {
      return List<String>.filled(digits.length, '*').join();
    }

    final hiddenPart = List<String>.filled(
      digits.length - 4,
      '*',
    ).join();
    final visiblePart = digits.substring(digits.length - 4);

    return '$hiddenPart$visiblePart';
  }

  int _findIndex({
    required String userId,
    required String notificationId,
  }) {
    return _notifications.indexWhere(
      (notification) =>
          notification.id == notificationId &&
          notification.recipientId == userId,
    );
  }
}