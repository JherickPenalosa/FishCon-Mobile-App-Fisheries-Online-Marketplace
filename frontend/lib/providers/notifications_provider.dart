import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import 'auth_provider.dart';
import 'settings_provider.dart';

/// Shared, session-only in-app notifications.
/// Create once at the application root and dispose before AuthProvider.
///
/// Event producers must validate their domain actions and recipients before
/// publishing. This provider is not a substitute for backend authorization.
class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider({
    required this._authProvider,
    this._settingsProvider,
  }) {
    _authProvider.addListener(_onAccountChanged);
    if (kDebugMode) {
      debugPrint('[$_traceTag] Initialized.');
    }
  }

  final AuthProvider _authProvider;
  final SettingsProvider? _settingsProvider;
  final List<AppNotification> _notifications = [];
  int _nextNotificationNumber = 1;

  String get _traceTag =>
      'FishCon notifications #${identityHashCode(this)}';

  void _onAccountChanged() {
    if (kDebugMode) {
      final user = _authProvider.currentUser;
      final accountId = user?.id ?? 'logged_out';
      final role = user == null
          ? 'none'
          : user.isBuyer
              ? 'buyer'
              : 'fisherman';
      final ownedCount = user == null
          ? 0
          : _notifications.where((item) => item.belongsTo(user.id)).length;
      debugPrint(
        '[$_traceTag] Account changed: $accountId | role: $role | '
        'stored: ${_notifications.length} | owned: $ownedCount',
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (kDebugMode) {
      debugPrint('[$_traceTag] Disposed.');
    }
    _authProvider.removeListener(_onAccountChanged);
    super.dispose();
  }

  // ==========================================================
  // ACCOUNT-SCOPED NOTIFICATION RETRIEVAL
  // ==========================================================

  /// Newest notifications first, limited to the authenticated recipient.
  List<AppNotification> get notifications {
    final user = _authProvider.currentUser;
    if (user == null) return const [];

    return List<AppNotification>.unmodifiable(
      _notifications.reversed.where(
        (notification) => notification.belongsTo(user.id),
      ),
    );
  }

  List<AppNotification> get unreadNotifications =>
      List<AppNotification>.unmodifiable(
        notifications.where((notification) => notification.isUnread),
      );

  int get unreadCount => unreadNotifications.length;

  bool get hasUnreadNotifications => unreadCount > 0;

  /// Finds an owned notification only. Unknown or unrelated IDs return null.
  AppNotification? notificationById(String notificationId) {
    final index = _ownedIndex(notificationId);
    return index < 0 ? null : _notifications[index];
  }

  int _ownedIndex(String notificationId) {
    final user = _authProvider.currentUser;
    if (user == null) return -1;

    final id = notificationId.trim();
    return _notifications.indexWhere(
      (notification) =>
          notification.id == id && notification.belongsTo(user.id),
    );
  }

  // ==========================================================
  // NOTIFICATION CREATION
  // ==========================================================

  /// Publishes a notification after a successful, validated domain event.
  /// Returns null on success (including intentional preference suppression)
  /// or a validation error on failure. Suppression does not change history.
  ///
  /// Unlike the read methods, this intentionally accepts a recipient other
  /// than the signed-in account. For example, a buyer requesting a catch
  /// must notify the fisherman, not the buyer.
  /// Only trusted application event producers should call this method.
  String? createNotification({
    required String recipientId,
    required AppNotificationType type,
    required String title,
    required String message,
    required String targetId,
  }) {
    if (_authProvider.currentUser == null) {
      return 'Log in before publishing a notification.';
    }

    final recipient = _authProvider.userById(recipientId.trim());
    if (recipient == null) {
      return 'Notification recipient not found.';
    }

    final heading = title.trim();
    final content = message.trim();
    final destination = targetId.trim();

    if (heading.isEmpty || content.isEmpty || destination.isEmpty) {
      return 'Notification title, message, and target are required.';
    }

    if (type == AppNotificationType.newCatch && !recipient.isBuyer) {
      return 'New catch notifications are intended for buyers.';
    }

    // Check the recipient's preferences, not the event sender's settings.
    // Until the shared settings provider is connected, keep all alerts enabled.
    if (_settingsProvider?.allowsNotification(
          recipientId: recipient.id,
          type: type,
        ) ==
        false) {
      if (kDebugMode) {
        debugPrint(
          '[$_traceTag] Suppressed by recipient preferences | '
          'recipient: ${recipient.id} | type: ${type.name}',
        );
      }
      // A muted alert is not a failed domain action. Do not allocate an ID,
      // append a notification, or notify listeners for an unchanged list.
      return null;
    }

    final now = DateTime.now();
    // Preserve session ordering even if the device clock moves backward.
    final createdAt =
        _notifications.isNotEmpty && now.isBefore(_notifications.last.createdAt)
        ? _notifications.last.createdAt
        : now;

    _notifications.add(
      AppNotification(
        id: 'notification_${_nextNotificationNumber++}',
        recipientId: recipient.id,
        type: type,
        title: heading,
        message: content,
        targetId: destination,
        createdAt: createdAt,
      ),
    );

    if (kDebugMode) {
      final created = _notifications.last;
      debugPrint(
        '[$_traceTag] Stored: ${created.id} | '
        'recipient: ${created.recipientId} | '
        'type: ${created.type.name} | '
        'target: ${created.targetId} | total: ${_notifications.length}',
      );
    }

    notifyListeners();
    return null;
  }

  // ==========================================================
  // READ STATUS MANAGEMENT
  // ==========================================================

  /// Marks one owned notification as read. Repeated calls are harmless.
  /// Returns null on success or an error if the record is inaccessible.
  String? markAsRead(String notificationId) {
    final index = _ownedIndex(notificationId);
    if (index < 0) {
      return 'Notification not found or access denied.';
    }

    final notification = _notifications[index];
    if (notification.isRead) return null;

    _notifications[index] = notification.markAsRead();
    notifyListeners();
    return null;
  }

  /// Marks all unread notifications of the current account as read.
  /// Other accounts' notifications are never changed.
  /// Returns null on success or an authentication error.
  String? markAllAsRead() {
    final user = _authProvider.currentUser;
    if (user == null) {
      return 'Log in before updating notifications.';
    }

    final now = DateTime.now();
    var changed = false;

    for (var index = 0; index < _notifications.length; index++) {
      final notification = _notifications[index];
      if (!notification.belongsTo(user.id) || notification.isRead) {
        continue;
      }

      _notifications[index] = notification.markAsRead(at: now);
      changed = true;
    }

    if (changed) notifyListeners();
    return null;
  }
}
