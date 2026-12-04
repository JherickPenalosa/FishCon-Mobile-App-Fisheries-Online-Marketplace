import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_comment.dart';
import '../providers/auth_provider.dart';
import '../providers/catches_provider.dart';
import '../providers/comments_provider.dart';
import '../widgets/comments/comment_card.dart';

/// Public discussion for a single catch within the authenticated workspace.
/// The provider is the authority for participation and comment ownership.
class CatchCommentsScreen extends StatefulWidget {
  const CatchCommentsScreen({
    super.key,
    required this.listingId,
    required this.authProvider,
    required this.catchesProvider,
    required this.commentsProvider,
    required this.onBack,
  });

  final String listingId;
  final AuthProvider authProvider;
  final CatchesProvider catchesProvider;
  final CommentsProvider commentsProvider;
  final VoidCallback onBack;

  @override
  State<CatchCommentsScreen> createState() => _CatchCommentsScreenState();
}

class _CatchCommentsScreenState extends State<CatchCommentsScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final Set<String> _collapsed = {};
  String? _replyToId;
  String? _editingId;
  String? _error;
  bool _confirmingDelete = false;
  late String? _accountId;

  CommentsProvider get _provider => widget.commentsProvider;

  @override
  void initState() {
    super.initState();
    _accountId = widget.authProvider.currentUser?.id;
    widget.authProvider.addListener(_onAccountChanged);
  }

  @override
  void didUpdateWidget(covariant CatchCommentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authProvider != widget.authProvider) {
      oldWidget.authProvider.removeListener(_onAccountChanged);
      widget.authProvider.addListener(_onAccountChanged);
    }
    final currentId = widget.authProvider.currentUser?.id;
    if (oldWidget.listingId != widget.listingId ||
        oldWidget.commentsProvider != widget.commentsProvider ||
        _accountId != currentId) {
      _accountId = currentId;
      _resetDraft();
      _collapsed.clear();
    }
  }

  void _onAccountChanged() {
    final currentId = widget.authProvider.currentUser?.id;
    if (!mounted || currentId == _accountId) return;
    setState(() {
      _accountId = currentId;
      _resetDraft();
      _collapsed.clear();
    });
  }

  void _resetDraft() {
    _focus.unfocus();
    _controller.clear();
    _replyToId = null;
    _editingId = null;
    _error = null;
  }

  @override
  void dispose() {
    widget.authProvider.removeListener(_onAccountChanged);
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showComposer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_focus.canRequestFocus) return;
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
      _focus.requestFocus();
    });
  }

  void _startReply(CatchComment comment) {
    if (!_provider.canComment(widget.listingId)) return;
    final current = _provider.commentById(comment.id);
    if (current == null || !current.belongsToListing(widget.listingId)) return;
    setState(() {
      _resetDraft();
      _replyToId = current.id;
    });
    _showComposer();
  }

  void _startEdit(CatchComment comment) {
    if (!_provider.canEditComment(comment.id)) return;
    final current = _provider.commentById(comment.id);
    if (current == null || !current.belongsToListing(widget.listingId)) return;
    setState(() {
      _resetDraft();
      _editingId = current.id;
      _controller.text = current.text;
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    });
    _showComposer();
  }

  void _submit() {
    final editingId = _editingId;
    final parentId = _replyToId;
    final content = _controller.text.trim();
    final error = editingId != null
        ? _provider.editComment(commentId: editingId, text: content)
        : _provider.addComment(
            listingId: widget.listingId,
            text: content,
            parentCommentId: parentId,
          );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      // Reveal the new reply, including any collapsed ancestor threads.
      var ancestor = parentId;
      while (ancestor != null) {
        _collapsed.remove(ancestor);
        ancestor = _provider.commentById(ancestor)?.parentCommentId;
      }
      _resetDraft();
    });
    _feedback(editingId != null ? 'Comment updated.' : 'Comment posted.');
  }

  void _feedback(String text) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _delete(CatchComment comment) async {
    if (_confirmingDelete || !_provider.canDeleteComment(comment.id)) return;
    final actorId = widget.authProvider.currentUser?.id;
    final listingId = widget.listingId;
    final provider = _provider;
    _confirmingDelete = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete comment?'),
          content: const Text('This comment will be permanently removed from this session.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (!mounted ||
          confirmed != true ||
          actorId != widget.authProvider.currentUser?.id ||
          listingId != widget.listingId ||
          provider != _provider) {
        return;
      }
      final error = provider.deleteComment(comment.id);
      if (!mounted) return;
      if (error != null) {
        _feedback(error);
        return;
      }
      setState(() {
        _collapsed.remove(comment.id);
        if (_editingId == comment.id || _replyToId == comment.id) {
          _resetDraft();
        }
      });
      _feedback('Comment deleted.');
    } finally {
      _confirmingDelete = false;
    }
  }

  Widget _header(String fishName, String fishermanName, int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton.icon(
        onPressed: widget.onBack,
        icon: const Icon(Icons.arrow_back),
        label: const Text('Back to catch'),
      ),
      const SizedBox(height: 12),
      const Text(
        'Questions & Comments',
        style: TextStyle(color: AppColors.textPrimary, fontSize: 27, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Text('$fishName · $fishermanName', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text(
        '$count ${count == 1 ? 'comment' : 'comments'} including replies. Keep discussions respectful and related to this catch.',
        style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
      ),
    ],
  );

  Widget _panel({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.divider),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  Widget _composer(bool canComment) {
    final editingId = _editingId;
    final parentId = _replyToId;
    final targetId = editingId ?? parentId;
    final target = targetId == null ? null : _provider.commentById(targetId);
    final editing = editingId != null;
    final validTarget = targetId == null ||
        (target != null && target.belongsToListing(widget.listingId));
    final allowed = editingId != null
        ? _provider.canEditComment(editingId)
        : canComment;
    final length = _controller.text.trim().runes.length;
    final tooLong = length > CatchComment.maxTextLength;
    final error = _error;

    if (!canComment && !editing) {
      return _panel(child: const Text(
        'Only buyers and the listing owner can post in this discussion.',
        style: TextStyle(color: AppColors.textSecondary),
      ));
    }

    return _panel(child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              editing ? 'Edit comment' : parentId != null ? 'Reply to ${target?.authorName ?? 'comment'}' : 'Join the discussion',
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (targetId != null)
              TextButton(onPressed: () => setState(_resetDraft), child: const Text('Cancel')),
          ],
        ),
        if (targetId != null && !validTarget) ...[
          const SizedBox(height: 8),
          const Text('This comment is no longer available. Cancel to start a new comment.', style: TextStyle(color: AppColors.error)),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          focusNode: _focus,
          enabled: allowed && validTarget,
          minLines: 3,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: editing ? 'Update your comment...' : parentId != null ? 'Write a reply...' : 'Ask a question about this catch...',
            border: const OutlineInputBorder(),
            errorText: tooLong ? 'Maximum ${CatchComment.maxTextLength} characters.' : null,
          ),
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 8),
        if (error != null) ...[
          Semantics(liveRegion: true, child: Text(error, style: const TextStyle(color: AppColors.error))),
          const SizedBox(height: 8),
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text('$length / ${CatchComment.maxTextLength} characters', style: TextStyle(color: tooLong ? AppColors.error : AppColors.textMuted)),
            FilledButton.icon(
              onPressed: allowed && validTarget && length > 0 && !tooLong ? _submit : null,
              icon: Icon(editing ? Icons.check : Icons.send_outlined, size: 18),
              label: Text(editing ? 'Save changes' : parentId != null ? 'Post reply' : 'Post comment'),
            ),
          ],
        ),
      ],
    ));
  }

  /// Flatten only visible branches. Iteration avoids recursive widget trees
  /// and preserves unlimited logical nesting while capping visual indentation.
  List<(CatchComment, int)> _visibleRows(Map<String?, List<CatchComment>> children) {
    final pending = <(CatchComment, int)>[
      for (final comment in (children[null] ?? const <CatchComment>[]).reversed) (comment, 0),
    ];
    final rows = <(CatchComment, int)>[];
    while (pending.isNotEmpty) {
      final entry = pending.removeLast();
      rows.add(entry);
      final (comment, depth) = entry;
      if (_collapsed.contains(comment.id)) continue;
      for (final reply in (children[comment.id] ?? const <CatchComment>[]).reversed) {
        pending.add((reply, depth + 1));
      }
    }
    return rows;
  }

  Widget _emptyState() => _panel(child: const Column(
    children: [
      Icon(Icons.forum_outlined, size: 42, color: AppColors.textMuted),
      SizedBox(height: 12),
      Text('No comments yet', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
      SizedBox(height: 8),
      Text('Questions and replies about this catch will appear here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
    ],
  ));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        final listing = widget.catchesProvider.listingById(widget.listingId);
        if (user == null || listing == null || !_provider.canViewDiscussion(widget.listingId)) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('This discussion is no longer available.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: widget.onBack, child: const Text('Go back')),
              ],
            ),
          ));
        }
        final comments = _provider.commentsForListing(widget.listingId);
        final canComment = _provider.canComment(widget.listingId);
        final children = <String?, List<CatchComment>>{};
        for (final comment in comments) {
          (children[comment.parentCommentId] ??= []).add(comment);
        }
        final rows = _visibleRows(children);

        return LayoutBuilder(builder: (context, constraints) {
          final compact = constraints.maxWidth < 600;
          final padding = compact ? 16.0 : 32.0;
          final step = compact ? 10.0 : 24.0;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(padding, padding, padding, 16),
                    sliver: SliverToBoxAdapter(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(listing.fishName, listing.fishermanName, comments.length),
                        const SizedBox(height: 20),
                        _composer(canComment),
                        const SizedBox(height: 24),
                        Text('Discussion (${comments.length})', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                      ],
                    )),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
                    sliver: rows.isEmpty
                        ? SliverToBoxAdapter(child: _emptyState())
                        : SliverList(delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final (comment, depth) = rows[index];
                              final author = widget.authProvider.userById(comment.authorId);
                              final replyCount = children[comment.id]?.length ?? 0;
                              final indent = (depth > 3 ? 3 : depth).toDouble() * step;
                              return Padding(
                                key: ValueKey(comment.id),
                                padding: EdgeInsets.only(left: indent, bottom: 12),
                                child: CommentCard(
                                  comment: comment,
                                  isListingOwner: listing.belongsTo(comment.authorId),
                                  isOwnComment: comment.isWrittenBy(user.id),
                                  authorRoleLabel: author == null ? null : author.isFisherman ? 'Fisherman' : 'Buyer',
                                  replyCount: replyCount,
                                  repliesExpanded: !_collapsed.contains(comment.id),
                                  onReply: canComment ? () => _startReply(comment) : null,
                                  onEdit: _provider.canEditComment(comment.id) ? () => _startEdit(comment) : null,
                                  onDelete: _provider.canDeleteComment(comment.id) ? () => _delete(comment) : null,
                                  onToggleReplies: replyCount == 0 ? null : () => setState(() {
                                    if (!_collapsed.remove(comment.id)) _collapsed.add(comment.id);
                                  }),
                                ),
                              );
                            },
                            childCount: rows.length,
                          )),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }
}
