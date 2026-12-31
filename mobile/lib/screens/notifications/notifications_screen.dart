import '../../widgets/harbor_banner.dart';
import '../../app/account_shell.dart';
import '../../widgets/workspace_empty_state.dart';
import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/app_notification.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.onSettingsPressed,
    required this.onNotificationSelected,
    this.onBackPressed,
  });

  final VoidCallback onSettingsPressed;
  final ValueChanged<AppNotification> onNotificationSelected;
  final VoidCallback? onBackPressed;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationDestination? _topic;
  static const topics = {
    NotificationDestination.order: 'Orders',
    NotificationDestination.conversation: 'Messages',
    NotificationDestination.catchListing: 'Catches',
    NotificationDestination.buyerRequest: 'Buyer requests',
  };
  bool _unreadOnly = false;
  bool _clearedAll = false;

  String _timeLabel(DateTime createdAt) {
    final localTime = createdAt.toLocal();
    final difference = DateTime.now().difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }

    return '${localTime.day}/${localTime.month}/${localTime.year}';
  }

  bool _isToday(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();

    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  IconData _eventIcon(NotificationType type) {
    return switch (type) {
      NotificationType.orderRequest => Icons.receipt_long_outlined,
      NotificationType.orderConfirmed => Icons.check_circle_outline,
      NotificationType.orderDeclined => Icons.cancel_outlined,
      NotificationType.orderCancelled => Icons.cancel_outlined,
      NotificationType.orderCompleted => Icons.task_alt,
      NotificationType.catchQuestion => Icons.chat_bubble_outline,
      NotificationType.commentReply => Icons.reply,
      NotificationType.privateMessage => Icons.mail_outline,
      NotificationType.newCatch => Icons.set_meal_outlined,
    };
  }

  void _openNotification(String userId, AppNotification notification) {
    context.read<NotificationsProvider>().setReadStatus(
      userId: userId,
      notificationId: notification.id,
      isRead: true,
    );

    widget.onNotificationSelected(notification.copyWith(isRead: true));
  }

  Future<void> _showSmsPreview(
    String userId,
    AppNotification notification,
  ) async {
    if (!notification.hasSmsPreview ||
        context.read<AuthProvider>().currentUser?.id != userId) {
      return;
    }

    context.read<NotificationsProvider>().setReadStatus(
      userId: userId,
      notificationId: notification.id,
      isRead: true,
    );

    final viewCatch = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('SMS Preview — Demo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'To: ${notification.maskedSmsRecipient}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Simulated — no SMS sent.',
                  style: TextStyle(
                    color: context.fishColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.fishColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.fishColors.border),
                  ),
                  child: SelectableText(
                    notification.simulatedSmsMessage ?? '',
                    style: const TextStyle(height: 1.5),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'This preview shows the catch details when the alert '
                  'was created. Open the catch to check its current '
                  'price and availability. A reservation requires '
                  'the fisherman’s confirmation.',
                  style: TextStyle(
                    color: context.fishColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('View catch'),
            ),
          ],
        );
      },
    );

    if (!mounted || viewCatch != true) {
      return;
    }

    if (context.read<AuthProvider>().currentUser?.id != userId) {
      return;
    }

    _openNotification(userId, notification);
  }

  void _deleteNotification(String userId, AppNotification notification) {
    final provider = context.read<NotificationsProvider>();

    final removed = provider.deleteNotification(
      userId: userId,
      notificationId: notification.id,
    );

    if (removed == null) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: const Text('Notification deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted ||
                context.read<AuthProvider>().currentUser?.id != userId) {
              return;
            }

            provider.restoreNotification(userId: userId, notification: removed);
          },
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear all notifications?'),
          content: const Text(
            'This removes your notifications. Your orders, '
            'posts, and messages will remain available.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    if (context.read<AuthProvider>().currentUser?.id != userId) {
      return;
    }

    // Remove a previous delete action so Undo cannot restore an alert
    // immediately after the user explicitly clears the entire list.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();

    context.read<NotificationsProvider>().clearAll(userId);

    setState(() {
      _clearedAll = true;
      _unreadOnly = false;
    });
  }

  Widget _notificationCard(String userId, AppNotification notification) {
    return Padding(
      key: ValueKey(notification.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: notification.isUnread
            ? context.fishColors.selectedBackground
            : context.fishColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: notification.isUnread
                ? context.fishColors.primary
                : context.fishColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openNotification(userId, notification),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(
                    _eventIcon(notification.type),
                    color: context.fishColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: notification.isUnread
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        style: TextStyle(
                          color: context.fishColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      if (notification.hasSmsPreview) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            _showSmsPreview(userId, notification);
                          },
                          child: const Text('SMS preview (Demo)'),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        '${_timeLabel(notification.createdAt)}'
                        '${notification.isUnread ? ' · Unread' : ''}',
                        style: TextStyle(
                          color: context.fishColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Notification options',
                  onSelected: (action) {
                    if (action == 'read') {
                      context.read<NotificationsProvider>().setReadStatus(
                        userId: userId,
                        notificationId: notification.id,
                        isRead: !notification.isRead,
                      );
                    } else if (action == 'delete') {
                      _deleteNotification(userId, notification);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'read',
                      child: Text(
                        notification.isRead ? 'Mark as unread' : 'Mark as read',
                      ),
                    ),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState({required String title, required String message}) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_none,
            color: context.fishColors.textMuted,
            size: 48,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.fishColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.id;

    if (userId == null) {
      return const SizedBox.shrink();
    }

    final provider = context.watch<NotificationsProvider>();
    final allNotifications = provider.notificationsFor(userId);
    final desktop = WorkspaceColumns.desktop(context);
    final visibleNotifications = provider
        .notificationsFor(userId, unreadOnly: _unreadOnly)
        .where((item) => _topic == null || item.destination == _topic);
    final unreadCount = provider.unreadCountFor(userId);

    final banner = HarborBanner(
      heading: 'Marketplace updates',
      description: 'Follow local catches, orders and replies in one place.',
      symbol: Icons.notifications_active_rounded,
      actions: [
        FilledButton.icon(
          onPressed: widget.onSettingsPressed,
          icon: const Icon(Icons.tune, size: 18),
          label: const Text('Manage alerts'),
        ),
        if (unreadCount > 0)
          OutlinedButton.icon(
            onPressed: () => provider.markAllAsRead(userId),
            icon: const Icon(Icons.done_all, size: 18),
            label: const Text('Mark all as read'),
          ),
      ],
    );
    final items = <Widget>[];
    String? previousGroup;

    for (final notification in visibleNotifications) {
      final group = _isToday(notification.createdAt) ? 'Today' : 'Earlier';

      if (group != previousGroup) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 12),
            child: Text(
              group,
              style: TextStyle(
                color: context.fishColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );

        previousGroup = group;
      }

      items.add(_notificationCard(userId, notification));
    }

    return Scaffold(
      appBar: FishConAppBar(
        title: 'Notifications',
        showBackButton: true,
        onBackPressed: widget.onBackPressed,
        isNotificationsPage: true,
        onSettingsPressed: widget.onSettingsPressed,
        onNotificationsPressed: () {},
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: allNotifications.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      banner,
                      WorkspaceEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: _clearedAll
                            ? 'All caught up'
                            : 'No notifications yet',
                        message: 'New alerts will appear when there is activity in your market.',
                        action: 'Browse catches',
                        onPressed: () => AccountShell.selectTab(context, 0),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      banner,
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ChoiceChip(
                            label: Text(
                              desktop
                                  ? 'All (${allNotifications.length})'
                                  : 'All',
                            ),
                            selected: !_unreadOnly,
                            onSelected: (_) {
                              setState(() {
                                _unreadOnly = false;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: Text('Unread ($unreadCount)'),
                            selected: _unreadOnly,
                            onSelected: (_) {
                              setState(() {
                                _unreadOnly = true;
                              });
                            },
                          ),

                          PopupMenuButton<String>(
                            tooltip: 'Manage notifications',
                            onSelected: (action) {
                              if (action == 'clearAll') {
                                _confirmClearAll(userId);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'clearAll',
                                child: Text('Clear all'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final entry in topics.entries)
                              FilterChip(
                                avatar: desktop
                                    ? Text(
                                        allNotifications
                                            .where(
                                              (n) =>
                                                  n.destination == entry.key &&
                                                  (!_unreadOnly || !n.isRead),
                                            )
                                            .length
                                            .toString(),
                                      )
                                    : null,
                                label: Text(entry.value),
                                selected: _topic == entry.key,
                                onSelected: (selected) => setState(
                                  () => _topic = selected ? entry.key : null,
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (visibleNotifications.isEmpty)
                        _emptyState(
                          title: _topic == null
                              ? 'No unread notifications'
                              : 'No matching notifications',
                          message: _topic != null
                              ? 'Clear the selected topic or change the read filter.'
                              : 'Select All to view your '
                                    'previous notifications.',
                        )
                      else
                        ...items,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
