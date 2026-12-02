import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/conversation.dart';

/// A reusable inbox preview. Navigation and read-state changes are handled
/// by the parent screen and MessagesProvider, not by this widget.
class ConversationCard extends StatelessWidget {
  const ConversationCard({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  String get _initials {
    final words = conversation.participantName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return '?';

    String firstLetter(String word) =>
        String.fromCharCode(word.runes.first).toUpperCase();

    if (words.length == 1) return firstLetter(words.first);
    return '${firstLetter(words.first)}${firstLetter(words.last)}';
  }

  String _activityLabel(BuildContext context) {
    final activity = conversation.lastActivityAt.toLocal();
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final labels = MaterialLocalizations.of(context);

    if (DateUtils.isSameDay(activity, now)) {
      return labels.formatTimeOfDay(
        TimeOfDay.fromDateTime(activity),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
    }

    if (DateUtils.isSameDay(activity, yesterday)) return 'Yesterday';

    return activity.year == now.year
        ? labels.formatShortMonthDay(activity)
        : labels.formatShortDate(activity);
  }

  Widget _unreadBadge() {
    final count = conversation.unreadCount;
    return Container(
      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        semanticsLabel: '$count unread ${count == 1 ? 'message' : 'messages'}',
        style: const TextStyle(
          color: AppColors.textOnPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = conversation.hasUnreadMessages;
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
                  radius: 24,
                  backgroundColor: AppColors.headerStart,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _initials,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.participantName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          conversation.participantRoleLabel,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _activityLabel(context),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        if (unread) _unreadBadge(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      conversation.previewText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: unread
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 14,
                        height: 1.4,
                      ),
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
    );
  }
}
