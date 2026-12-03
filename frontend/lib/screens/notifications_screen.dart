import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_notification.dart';
import '../providers/auth_provider.dart';
import '../providers/notifications_provider.dart';
import '../widgets/notifications/notification_card.dart';

/// Account-specific activity history. The root handles navigation and must
/// recheck access to the catch, reservation, or conversation being opened.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.authProvider,
    required this.notificationsProvider,
    required this.onNotificationSelected,
  });

  final AuthProvider authProvider;
  final NotificationsProvider notificationsProvider;
  final ValueChanged<AppNotification> onNotificationSelected;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;
  String? _error;

  void _selectFilter(bool unreadOnly) {
    setState(() {
      _unreadOnly = unreadOnly;
      _error = null;
    });
  }

  void _markAllAsRead() {
    final error = widget.notificationsProvider.markAllAsRead();
    if (!mounted) return;
    setState(() => _error = error);
  }

  void _openNotification(String notificationId) {
    final provider = widget.notificationsProvider;
    final owned = provider.notificationById(notificationId);
    final user = widget.authProvider.currentUser;

    if (user == null || owned == null || !owned.belongsTo(user.id)) {
      setState(() => _error = 'Notification not found or access denied.');
      return;
    }

    final error = provider.markAsRead(owned.id);
    if (!mounted) return;
    setState(() => _error = error);
    if (error != null) return;

    // Retrieve the updated record, checking ownership again before handing
    // it to the application root. A target may have been deleted or changed.
    final updated = provider.notificationById(owned.id);
    final currentUser = widget.authProvider.currentUser;
    if (updated == null ||
        currentUser == null ||
        !updated.belongsTo(currentUser.id)) {
      return;
    }

    widget.onNotificationSelected(updated);
  }

  Widget _metric(String label, int count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$count',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _summary(int total, int unread) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Wrap(
        spacing: 28,
        runSpacing: 16,
        children: [
          _metric('Notifications', total),
          _metric('Unread', unread),
          _metric('Read', total - unread),
        ],
      ),
    );
  }

  Widget _filters(int total, int unread) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          label: Text('All ($total)'),
          selected: !_unreadOnly,
          onSelected: (_) => _selectFilter(false),
        ),
        ChoiceChip(
          label: Text('Unread ($unread)'),
          selected: _unreadOnly,
          onSelected: (_) => _selectFilter(true),
        ),
      ],
    );
  }

  Widget _emptyState({required bool hasNotifications}) {
    final title = hasNotifications
        ? 'You are all caught up'
        : 'No notifications yet';
    final description = hasNotifications
        ? 'You have read all your notifications. View All to revisit past activity.'
        : 'Updates about nearby catches, reservations and private messages will appear here as they become available.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasNotifications
                ? Icons.notifications_none
                : Icons.notifications_off_outlined,
            size: 44,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (hasNotifications && _unreadOnly) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _selectFilter(false),
              child: const Text('View all notifications'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _header(int total, int unread, int visibleCount, bool isFisherman) {
    final error = _error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            OutlinedButton.icon(
              onPressed: unread == 0 ? null : _markAllAsRead,
              icon: const Icon(Icons.done_all, size: 20),
              label: const Text('Mark all as read'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          isFisherman
              ? 'Stay updated with buyer requests, reservation activity and private messages.'
              : 'Stay updated with nearby catches, reservation activity and private messages.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        _summary(total, unread),
        const SizedBox(height: 20),
        _filters(total, unread),
        const SizedBox(height: 16),
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(error, style: const TextStyle(color: AppColors.error)),
          ),
          const SizedBox(height: 12),
        ],
        Semantics(
          liveRegion: true,
          child: Text(
            'Showing $visibleCount of $total notifications · Newest first',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // NotificationsProvider forwards authentication changes as well.
    return ListenableBuilder(
      listenable: widget.notificationsProvider,
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        if (user == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Log in to view your notifications.'),
            ),
          );
        }

        final notifications = widget.notificationsProvider.notifications;
        final unread = notifications.where((item) => item.isUnread).toList();
        final results = _unreadOnly ? unread : notifications;

        return LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 20.0 : 32.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: CustomScrollView(
                  key: ValueKey('notifications_${user.id}'),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(padding, padding, padding, 20),
                      sliver: SliverToBoxAdapter(
                        child: _header(
                          notifications.length,
                          unread.length,
                          results.length,
                          user.isFisherman,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
                      sliver: results.isEmpty
                          ? SliverToBoxAdapter(
                              child: _emptyState(
                                hasNotifications: notifications.isNotEmpty,
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final notification = results[index];
                                  return Padding(
                                    key: ValueKey(notification.id),
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: NotificationCard(
                                      notification: notification,
                                      onTap: () =>
                                          _openNotification(notification.id),
                                    ),
                                  );
                                },
                                childCount: results.length,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
