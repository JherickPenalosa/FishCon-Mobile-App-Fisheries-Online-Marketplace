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
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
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

  void _openNotification(
    String userId,
    AppNotification notification,
  ) {
    context.read<NotificationsProvider>().setReadStatus(
          userId: userId,
          notificationId: notification.id,
          isRead: true,
        );

    widget.onNotificationSelected(
      notification.copyWith(isRead: true),
    );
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Simulated — no SMS sent.',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: SelectableText(
                    notification.simulatedSmsMessage ?? '',
                    style: const TextStyle(height: 1.5),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'This preview shows the catch details when the alert '
                  'was created. Open the catch to check its current '
                  'price and availability. A reservation requires '
                  'the fisherman’s confirmation.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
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

  void _deleteNotification(
    String userId,
    AppNotification notification,
  ) {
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

            provider.restoreNotification(
              userId: userId,
              notification: removed,
            );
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

  Widget _notificationCard(
    String userId,
    AppNotification notification,
  ) {
    return Padding(
      key: ValueKey(notification.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: notification.isUnread
            ? AppColors.selectedBackground
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: notification.isUnread
                ? AppColors.primary
                : AppColors.border,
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
                    color: AppColors.primary,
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
                        style: const TextStyle(
                          color: AppColors.textSecondary,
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
                        style: const TextStyle(
                          color: AppColors.textMuted,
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
                      context
                          .read<NotificationsProvider>()
                          .setReadStatus(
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
                        notification.isRead
                            ? 'Mark as unread'
                            : 'Mark as read',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState({
    required String title,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.notifications_none,
            color: AppColors.textMuted,
            size: 48,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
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
    final visibleNotifications = provider.notificationsFor(
      userId,
      unreadOnly: _unreadOnly,
    );
    final unreadCount = provider.unreadCountFor(userId);

    final items = <Widget>[];
    String? previousGroup;

    for (final notification in visibleNotifications) {
      final group = _isToday(notification.createdAt)
          ? 'Today'
          : 'Earlier';

      if (group != previousGroup) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 12),
            child: Text(
              group,
              style: const TextStyle(
                color: AppColors.textSecondary,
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
            constraints: const BoxConstraints(maxWidth: 600),
            child: allNotifications.isEmpty
                ? Center(
                    child: _emptyState(
                      title: _clearedAll
                          ? 'You’re all caught up'
                          : 'No notifications yet',
                      message: _clearedAll
                          ? 'You have no notifications to display.'
                          : 'Local catch alerts, order updates, messages, '
                              'and replies will appear here.',
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: !_unreadOnly,
                            onSelected: (_) {
                              setState(() {
                                _unreadOnly = false;
                              });
                            },
                          ),
                          const SizedBox(width: 10),
                          ChoiceChip(
                            label: Text('Unread ($unreadCount)'),
                            selected: _unreadOnly,
                            onSelected: (_) {
                              setState(() {
                                _unreadOnly = true;
                              });
                            },
                          ),
                          const Spacer(),
                          PopupMenuButton<String>(
                            tooltip: 'Manage notifications',
                            onSelected: (action) {
                              if (action == 'readAll') {
                                provider.markAllAsRead(userId);
                              } else if (action == 'clearAll') {
                                _confirmClearAll(userId);
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'readAll',
                                enabled: unreadCount > 0,
                                child: const Text('Mark all as read'),
                              ),
                              const PopupMenuItem(
                                value: 'clearAll',
                                child: Text('Clear all'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (visibleNotifications.isEmpty)
                        _emptyState(
                          title: 'No unread notifications',
                          message: 'Select All to view your '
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