import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/app_notification.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import '../providers/settings_provider.dart';

/// Shows temporary banners for new notifications received by
/// the currently logged-in account.
class InAppNotificationListener extends StatefulWidget {
  const InAppNotificationListener({
    super.key,
    required this.child,
    required this.onNotificationSelected,
  });

  final Widget child;
  final ValueChanged<AppNotification> onNotificationSelected;

  @override
  State<InAppNotificationListener> createState() =>
      _InAppNotificationListenerState();
}

class _InAppNotificationListenerState
    extends State<InAppNotificationListener> {
  final Set<String> _knownIds = {};
  final List<AppNotification> _queue = [];

  String? _accountId;
  AppNotification? _activeNotification;

  Timer? _dismissTimer;

  bool _initialized = false;
  bool _checkScheduled = false;

  static const Duration _bannerDuration = Duration(seconds: 5);

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  bool _bannerEnabled(AppNotification notification) {
    final accountId = _accountId;

    if (accountId == null ||
        notification.recipientId != accountId) {
      return false;
    }

    final settings = context
        .read<SettingsProvider>()
        .settingsFor(accountId);

    // Transaction alerts remain enabled.
    if (notification.isOrderUpdate) {
      return true;
    }

    return switch (notification.type) {
      NotificationType.privateMessage =>
        settings.messageAlertsEnabled,

      NotificationType.catchQuestion ||
      NotificationType.commentReply =>
        settings.replyAlertsEnabled,

      // Local catch alerts are enabled in this prototype.
      // The SMS preview is a demo and does not send a real message.
      NotificationType.newCatch => true,

      _ => true,
    };
  }

  void _scheduleCheck() {
    if (_checkScheduled) {
      return;
    }

    _checkScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;

      if (mounted) {
        _checkNotifications();
      }
    });
  }

  void _checkNotifications() {
    final accountId =
        context.read<AuthProvider>().currentUser?.id;

    final provider = context.read<NotificationsProvider>();

    // Existing alerts remain in Notifications without replaying
    // as banners when an account logs in.
    if (!_initialized || accountId != _accountId) {
      _dismissTimer?.cancel();
      _dismissTimer = null;

      final existing = accountId == null
          ? const <AppNotification>[]
          : provider.notificationsFor(accountId);

      setState(() {
        _initialized = true;
        _accountId = accountId;
        _activeNotification = null;
        _queue.clear();

        _knownIds
          ..clear()
          ..addAll(existing.map((notification) => notification.id));
      });

      return;
    }

    if (accountId == null) {
      return;
    }

    final notifications = provider.notificationsFor(accountId);

    final byId = <String, AppNotification>{
      for (final notification in notifications)
        notification.id: notification,
    };

    // Process newly received alerts in chronological order.
    for (final notification in notifications.reversed) {
      final isNew = _knownIds.add(notification.id);

      if (isNew &&
          notification.isUnread &&
          _bannerEnabled(notification)) {
        _queue.add(notification);
      }
    }

    // Remove queued alerts that have been read, deleted, or disabled.
    _queue.removeWhere((notification) {
      final current = byId[notification.id];

      return current == null ||
          current.isRead ||
          !_bannerEnabled(current);
    });

    bool activeChanged = false;

    final active = _activeNotification;

    if (active != null) {
      final current = byId[active.id];

      if (current == null ||
          current.isRead ||
          !_bannerEnabled(current)) {
        _dismissTimer?.cancel();
        _dismissTimer = null;
        _activeNotification = null;
        activeChanged = true;
      }
    }

    if (_activeNotification == null && _queue.isNotEmpty) {
      _activeNotification = _queue.removeAt(0);
      activeChanged = true;

      _dismissTimer?.cancel();
      _dismissTimer = Timer(_bannerDuration, _dismissBanner);
    }

    if (activeChanged) {
      setState(() {});
    }
  }

  /// Closing or timing out does not mark the alert as read.
  void _dismissBanner() {
    if (!mounted) {
      return;
    }

    _dismissTimer?.cancel();
    _dismissTimer = null;

    setState(() {
      _activeNotification = null;
    });

    _scheduleCheck();
  }

  void _openNotification(AppNotification notification) {
    final currentUser = context.read<AuthProvider>().currentUser;

    if (currentUser == null ||
        currentUser.id != notification.recipientId) {
      _dismissBanner();
      return;
    }

    context.read<NotificationsProvider>().setReadStatus(
          userId: currentUser.id,
          notificationId: notification.id,
          isRead: true,
        );

    _dismissBanner();

    widget.onNotificationSelected(
      notification.copyWith(isRead: true),
    );
  }

  Widget _banner(AppNotification notification) {
    return Semantics(
      liveRegion: true,
      child: Material(
        color: AppColors.surfaceElevated,
        elevation: 8,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(
            color: AppColors.primary,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openNotification(notification),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        notification.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      if (notification.isNewCatchAlert &&
                          notification.hasSmsPreview) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'SMS preview available in Notifications (Demo).',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss notification banner',
                  onPressed: _dismissBanner,
                  color: AppColors.textSecondary,
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountId =
        context.watch<AuthProvider>().currentUser?.id;

    context.watch<NotificationsProvider>();
    context.watch<SettingsProvider>();

    _scheduleCheck();

    final active = _activeNotification;

    // Prevent the previous account's banner appearing during a switch.
    final showBanner = active != null &&
        accountId != null &&
        active.recipientId == accountId;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (showBanner)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 12,
            right: 12,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: _banner(active),
              ),
            ),
          ),
      ],
    );
  }
}