import 'confirm_action.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import '../models/post_comment.dart';
import '../providers/auth_provider.dart';
import '../providers/buyer_requests_provider.dart';
import '../providers/catches_provider.dart';
import '../providers/comments_provider.dart';

/// Public conversation displayed inside a scrollable post-details screen.
class PostCommentsSection extends StatefulWidget {
  const PostCommentsSection({
    super.key,
    required this.postType,
    required this.postId,
    this.onCatchSelected,
  });

  final CommentPostType postType;
  final String postId;
  final ValueChanged<CatchListing>? onCatchSelected;

  @override
  State<PostCommentsSection> createState() => _PostCommentsSectionState();
}

class _PostCommentsSectionState extends State<PostCommentsSection> {
  final _formKey = GlobalKey<FormState>();
  final _composerKey = GlobalKey();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  String? _editingId;
  String? _replyToId;
  String? _attachedCatchId;
  String? _error;

  @override
  void didUpdateWidget(covariant PostCommentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.postId != widget.postId ||
        oldWidget.postType != widget.postType) {
      _controller.clear();
      _editingId = null;
      _replyToId = null;
      _attachedCatchId = null;
      _error = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateLabel(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '${local.day}/${local.month}/${local.year}'
        ' · $hour:$minute $period';
  }

  void _focusComposer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _focusNode.requestFocus();

      final composerContext = _composerKey.currentContext;

      if (composerContext != null) {
        Scrollable.ensureVisible(
          composerContext,
          duration: const Duration(milliseconds: 250),
          alignment: 0.2,
        );
      }
    });
  }

  /// Keeps the exact comment being answered, even when it is a reply.
  void _startReply(PostComment comment) {
    setState(() {
      _editingId = null;
      _replyToId = comment.id;
      _attachedCatchId = null;
      _error = null;
      _controller.clear();
    });

    _focusComposer();
  }

  void _startEdit(PostComment comment) {
    setState(() {
      _editingId = comment.id;
      _replyToId = null;
      _attachedCatchId = comment.attachedCatchId;
      _error = null;
      _controller.text = comment.text;
    });

    _focusComposer();
  }

  void _resetComposer() {
    setState(() {
      _editingId = null;
      _replyToId = null;
      _attachedCatchId = null;
      _error = null;
      _controller.clear();
    });

    _focusNode.unfocus();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final author = context.read<AuthProvider>().currentUser;

    if (author == null) {
      return;
    }

    final provider = context.read<CommentsProvider>();
    final String? error;

    if (_editingId != null) {
      error = provider.updateComment(
        author: author,
        commentId: _editingId!,
        text: _controller.text,
        attachedCatchId: _attachedCatchId,
      );
    } else {
      error = provider.addComment(
        author: author,
        postType: widget.postType,
        postId: widget.postId,
        text: _controller.text,
        parentCommentId: _replyToId,
        attachedCatchId: _attachedCatchId,
      );
    }

    if (error != null) {
      setState(() {
        _error = error;
      });
      return;
    }

    _resetComposer();
  }

  Future<void> _deleteComment(PostComment comment) async {
    final accountId = context.read<AuthProvider>().currentUser?.id;

    if (accountId == null) {
      return;
    }

    final confirmed = await confirmAction(
      context,
      title: 'Delete this comment?',
      message: 'Existing replies will remain in the conversation.',
      action: 'Delete',
      icon: Icons.delete_outline,
    );

    if (!mounted || confirmed != true) {
      return;
    }

    final author = context.read<AuthProvider>().currentUser;

    if (author == null || author.id != accountId) {
      return;
    }

    final error = context.read<CommentsProvider>().deleteComment(
      author: author,
      commentId: comment.id,
    );

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    if (_editingId == comment.id || _replyToId == comment.id) {
      _resetComposer();
    }
  }

  Future<void> _chooseCatch() async {
    final author = context.read<AuthProvider>().currentUser;

    if (author == null || !author.isFisherman) {
      return;
    }

    final listings = context
        .read<CatchesProvider>()
        .listingsFor(author.id)
        .where((listing) => listing.canOrder)
        .toList();

    if (listings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Publish an available catch before attaching a listing.',
          ),
        ),
      );
      return;
    }

    final selectedId = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Attach Your Catch'),
          children: [
            for (final listing in listings)
              SimpleDialogOption(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop(listing.id);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.fishName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '₱${_number(listing.pricePerKg)}/kg · '
                      '${_number(listing.availableQuantityKg)} kg available',
                      style: TextStyle(color: context.fishColors.textSecondary),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );

    if (!mounted ||
        selectedId == null ||
        context.read<AuthProvider>().currentUser?.id != author.id) {
      return;
    }

    setState(() {
      _attachedCatchId = selectedId;
      _error = null;
    });
  }

  Widget _attachment(String catchId) {
    final listing = context.read<CatchesProvider>().listingById(catchId);

    if (listing == null) {
      return Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text(
          'Attached catch is no longer available.',
          style: TextStyle(color: context.fishColors.textMuted, fontSize: 13),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton(
        onPressed: widget.onCatchSelected == null
            ? null
            : () => widget.onCatchSelected!(listing),
        child: Text(
          '${listing.fishName} · '
          '₱${_number(listing.pricePerKg)}/kg\n'
          '${listing.availability.label}',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _commentCard({
    required PostComment comment,
    required bool acceptingComments,
    required bool isReply,
  }) {
    final auth = context.read<AuthProvider>();
    final comments = context.read<CommentsProvider>();

    final author = auth.userById(comment.authorId);
    final isOwner = auth.currentUser?.id == comment.authorId;

    final parent = comment.parentCommentId == null
        ? null
        : comments.commentById(comment.parentCommentId!);

    final parentAuthor = parent == null ? null : auth.userById(parent.authorId);

    return Padding(
      key: ValueKey(comment.id),
      // All responses share one indentation level.
      padding: EdgeInsets.only(left: isReply ? 24 : 0, bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isReply
              ? context.fishColors.selectedBackground
              : context.fishColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.fishColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: context.fishColors.surfaceElevated,
                  foregroundColor: context.fishColors.primary,
                  child: Text(
                    author?.initials ?? '?',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    author?.fullName ?? 'Profile unavailable',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (isOwner && !comment.isDeleted)
                  PopupMenuButton<String>(
                    tooltip: 'Comment options',
                    onSelected: (action) {
                      if (action == 'edit') {
                        _startEdit(comment);
                      } else if (action == 'delete') {
                        _deleteComment(comment);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        enabled: acceptingComments,
                        child: const Text('Edit'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
              ],
            ),
            if (isReply) ...[
              const SizedBox(height: 6),
              Text(
                'Replying to ${parentAuthor?.fullName ?? 'a comment'}'
                '${parent?.isDeleted == true ? ' · Deleted comment' : ''}',
                style: TextStyle(
                  color: context.fishColors.primary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              comment.displayText,
              style: TextStyle(
                color: comment.isDeleted
                    ? context.fishColors.textMuted
                    : context.fishColors.textPrimary,
                fontStyle: comment.isDeleted
                    ? FontStyle.italic
                    : FontStyle.normal,
                height: 1.5,
              ),
            ),
            if (comment.hasAttachedCatch) _attachment(comment.attachedCatchId!),
            const SizedBox(height: 10),
            Text(
              '${_dateLabel(comment.createdAt)}'
              '${comment.isEdited ? ' · Edited' : ''}',
              style: TextStyle(
                color: context.fishColors.textMuted,
                fontSize: 12,
              ),
            ),
            if (!comment.isDeleted && acceptingComments)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _startReply(comment),
                  icon: const Icon(Icons.reply_rounded, size: 18),
                  label: const Text('Reply'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final catches = context.watch<CatchesProvider>();
    final requests = context.watch<BuyerRequestsProvider>();
    final comments = context.watch<CommentsProvider>();

    final bool acceptingComments;

    switch (widget.postType) {
      case CommentPostType.catchListing:
        final listing = catches.listingById(widget.postId);
        acceptingComments = listing != null && !listing.isUnavailable;
        break;

      case CommentPostType.buyerRequest:
        final request = requests.requestById(widget.postId);
        acceptingComments = request != null && request.isOpen;
        break;
    }

    final roots = comments.commentsFor(
      postType: widget.postType,
      postId: widget.postId,
      topLevelOnly: true,
    );

    final count = comments.commentCountFor(
      postType: widget.postType,
      postId: widget.postId,
    );

    final replyTarget = _replyToId == null
        ? null
        : comments.commentById(_replyToId!);

    final replyAuthor = replyTarget == null
        ? null
        : auth.userById(replyTarget.authorId);

    final attached = _attachedCatchId == null
        ? null
        : catches.listingById(_attachedCatchId!);

    final canAttach =
        user.isFisherman && widget.postType == CommentPostType.buyerRequest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Comments and Replies ($count)',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Comments are public. Ordering through a catch listing '
          'is required to request fish.',
          style: TextStyle(
            color: context.fishColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        if (roots.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: context.fishColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.fishColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.forum_outlined, color: context.fishColors.primary),
                const SizedBox(width: 12),
                const Expanded(child: Text('No comments yet.')),
              ],
            ),
          ),
        for (final root in roots) ...[
          _commentCard(
            comment: root,
            acceptingComments: acceptingComments,
            isReply: false,
          ),
          for (final reply in comments.threadRepliesTo(root.id))
            _commentCard(
              comment: reply,
              acceptingComments: acceptingComments,
              isReply: true,
            ),
        ],
        const SizedBox(height: 8),
        if (!acceptingComments)
          Text(
            'This post is not accepting comments.',
            style: TextStyle(
              color: context.fishColors.textSecondary,
              height: 1.5,
            ),
          )
        else
          Form(
            key: _formKey,
            child: Column(
              key: _composerKey,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_editingId != null || _replyToId != null)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _editingId != null
                              ? 'Editing your comment'
                              : 'Replying to '
                                    '${replyAuthor?.fullName ?? 'a comment'}',
                          style: TextStyle(
                            color: context.fishColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _resetComposer,
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                TextFormField(
                  controller: _controller,
                  focusNode: _focusNode,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: CommentsProvider.maxCommentLength,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    labelText: _replyToId != null
                        ? 'Write a reply'
                        : 'Write a comment',
                  ),
                  onChanged: (_) {
                    if (_error != null) {
                      setState(() {
                        _error = null;
                      });
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your comment.';
                    }

                    if (value.trim().length >
                        CommentsProvider.maxCommentLength) {
                      return 'Your comment is too long.';
                    }

                    return null;
                  },
                ),
                if (_attachedCatchId != null)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          attached == null
                              ? 'Attached catch unavailable'
                              : 'Attached: ${attached.fishName}',
                          style: TextStyle(
                            color: context.fishColors.textSecondary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _attachedCatchId = null;
                            _error = null;
                          });
                        },
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                if (canAttach)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _chooseCatch,
                      child: Text(
                        _attachedCatchId == null
                            ? 'Attach Your Catch'
                            : 'Change Attached Catch',
                      ),
                    ),
                  ),
                if (_error != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: context.fishColors.error,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                ElevatedButton.icon(
                  icon: Icon(
                    _editingId != null ? Icons.check : Icons.send_outlined,
                    size: 18,
                  ),
                  onPressed: _submit,
                  label: Text(
                    _editingId != null
                        ? 'Save Comment'
                        : _replyToId != null
                        ? 'Send Reply'
                        : 'Send Comment',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
