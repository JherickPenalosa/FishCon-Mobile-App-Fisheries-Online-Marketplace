import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/app_notification.dart';

/// A display-only notification preview. The parent screen is responsible
/// for checking ownership, marking notifications as read, and navigation.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  IconData get _eventIcon => switch (notification.type) {
    AppNotificationType.newCatch => Icons.set_meal_outlined,
    AppNotificationType.reservationRequested => Icons.assignment_outlined,
    AppNotificationType.reservationConfirmed => Icons.check_circle_outline,
    AppNotificationType.reservationDeclined => Icons.cancel_outlined,
    AppNotificationType.reservationCancelled => Icons.undo,
    AppNotificationType.reservationCompleted => Icons.task_alt,
    AppNotificationType.newMessage => Icons.chat_bubble_outline,
    AppNotificationType.catchComment => Icons.comment_outlined,
    AppNotificationType.commentReply => Icons.reply,
  };

  Color get _eventColor => switch (notification.type) {
    AppNotificationType.newCatch => AppColors.primary,
    AppNotificationType.reservationRequested => AppColors.warning,
    AppNotificationType.reservationConfirmed => AppColors.success,
    AppNotificationType.reservationDeclined => AppColors.error,
    AppNotificationType.reservationCancelled => AppColors.textMuted,
    AppNotificationType.reservationCompleted => AppColors.success,
    AppNotificationType.newMessage => AppColors.primary,
    AppNotificationType.catchComment => AppColors.primary,
    AppNotificationType.commentReply => AppColors.primary,
  };

  String _timestampLabel(BuildContext context) {
    final createdAt = notification.createdAt.toLocal();
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final labels = MaterialLocalizations.of(context);
    final time = labels.formatTimeOfDay(
      TimeOfDay.fromDateTime(createdAt),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    if (DateUtils.isSameDay(createdAt, now)) {
      return 'Today, $time';
    }
    if (DateUtils.isSameDay(createdAt, yesterday)) {
      return 'Yesterday, $time';
    }

    final date = createdAt.year == now.year
        ? labels.formatShortMonthDay(createdAt)
        : labels.formatShortDate(createdAt);
    return '$date, $time';
  }

  Widget _unreadIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'Unread',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = notification.isUnread;
    final radius = BorderRadius.circular(14);

    return Material(
      color: unread ? AppColors.selectedBackground : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: unread ? AppColors.primary : AppColors.divider,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.inputBackground,
                    child: Icon(_eventIcon, color: _eventColor, size: 23),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: unread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        style: TextStyle(
                          color: unread
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _timestampLabel(context),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          if (unread) _unreadIndicator(),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
