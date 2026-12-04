import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/catch_comment.dart';

/// Displays a single public comment or reply. The parent discussion screen
/// supplies permission-checked callbacks and renders nested replies separately.
class CommentCard extends StatelessWidget {
  const CommentCard({
    super.key,
    required this.comment,
    this.isListingOwner = false,
    this.isOwnComment = false,
    this.authorRoleLabel,
    this.replyCount = 0,
    this.repliesExpanded = false,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onToggleReplies,
  }) : assert(replyCount >= 0);

  final CatchComment comment;
  final bool isListingOwner;
  final bool isOwnComment;
  final String? authorRoleLabel;
  final int replyCount;
  final bool repliesExpanded;

  /// Null callbacks hide unavailable actions. The provider must still
  /// validate permissions when the parent executes an action.
  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleReplies;

  String get _initials {
    final words = comment.authorName.trim().split(RegExp(r'\s+'));
    String firstLetter(String word) =>
        String.fromCharCode(word.runes.first).toUpperCase();

    if (words.first.isEmpty) return '?';
    if (words.length == 1) return firstLetter(words.first);
    return '${firstLetter(words.first)}${firstLetter(words.last)}';
  }

  String _timestampLabel(BuildContext context) {
    final createdAt = comment.createdAt.toLocal();
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final labels = MaterialLocalizations.of(context);
    final time = labels.formatTimeOfDay(
      TimeOfDay.fromDateTime(createdAt),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    if (DateUtils.isSameDay(createdAt, now)) return 'Today, $time';
    if (DateUtils.isSameDay(createdAt, yesterday)) return 'Yesterday, $time';

    final date = createdAt.year == now.year
        ? labels.formatShortMonthDay(createdAt)
        : labels.formatShortDate(createdAt);
    return '$date, $time';
  }

  Widget _label(String text, {Color color = AppColors.textMuted}) {
    return Text(text, style: TextStyle(color: color, fontSize: 12));
  }

  Widget _action({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color color = AppColors.primary,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = authorRoleLabel?.trim();
    final reply = onReply;
    final edit = onEdit;
    final delete = onDelete;
    final toggle = onToggleReplies;
    final replyLabel = '$replyCount ${replyCount == 1 ? 'reply' : 'replies'}';
    final hasActions = reply != null ||
        (isOwnComment && (edit != null || (delete != null && replyCount == 0))) ||
        replyCount > 0;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Padding(
        padding: EdgeInsets.all(comment.isReply ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: comment.isReply ? 17 : 21,
                    backgroundColor: AppColors.headerStart,
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _initials,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.authorName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isListingOwner)
                            _label('Listing owner', color: AppColors.primary)
                          else if (role != null && role.isNotEmpty)
                            _label(role, color: AppColors.primary),
                          if (isOwnComment) _label('You'),
                          _label(_timestampLabel(context)),
                          if (comment.isEdited) _label('Edited'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              comment.text,
              softWrap: true,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (hasActions) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (reply != null)
                    _action(label: 'Reply', icon: Icons.reply, onPressed: reply),
                  if (isOwnComment && edit != null)
                    _action(label: 'Edit', icon: Icons.edit_outlined, onPressed: edit),
                  if (isOwnComment && delete != null && replyCount == 0)
                    _action(
                      label: 'Delete',
                      icon: Icons.delete_outline,
                      onPressed: delete,
                      color: AppColors.error,
                    ),
                  if (replyCount > 0)
                    if (toggle != null)
                      _action(
                        label: repliesExpanded ? 'Hide $replyLabel' : 'View $replyLabel',
                        icon: repliesExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        onPressed: toggle,
                      )
                    else
                      _label(replyLabel),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
