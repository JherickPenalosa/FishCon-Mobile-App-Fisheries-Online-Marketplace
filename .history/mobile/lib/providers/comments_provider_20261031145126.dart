import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/post_comment.dart';
import 'buyer_requests_provider.dart';
import 'catches_provider.dart';
import 'notifications_provider.dart';

/// Manages public comments and replies during the current session.
///
/// Write methods return null on success or an error message on failure.
class CommentsProvider extends ChangeNotifier {
  CommentsProvider({
    required this._catchesProvider,
    required this._buyerRequestsProvider,
    required this._notificationsProvider,
  });

  final CatchesProvider _catchesProvider;
  final BuyerRequestsProvider _buyerRequestsProvider;
  final NotificationsProvider _notificationsProvider;

  final List<PostComment> _comments = [];

  int _nextCommentNumber = 1;

  static const int maxCommentLength = 2000;

  PostComment? commentById(String commentId) {
    for (final comment in _comments) {
      if (comment.id == commentId) {
        return comment;
      }
    }

    return null;
  }

  /// Returns top-level comments or all comments for the selected post.
  ///
  /// Deleted placeholders remain so existing threads stay readable.
  List<PostComment> commentsFor({
    required CommentPostType postType,
    required String postId,
    bool topLevelOnly = false,
  }) {
    return _sorted(
      _comments.where(
        (comment) =>
            comment.postType == postType &&
            comment.postId == postId &&
            (!topLevelOnly || !comment.isReply),
      ),
    );
  }

  /// Returns only the direct replies to a particular comment.
  List<PostComment> repliesTo(String parentCommentId) {
    return _sorted(
      _comments.where(
        (comment) => comment.parentCommentId == parentCommentId,
      ),
    );
  }

  /// Returns every reply beneath a top-level comment.
  ///
  /// Includes replies to replies, ordered by creation time.
  /// The UI can display them at one visual indentation level while
  /// each comment retains the exact comment it answers.
  List<PostComment> threadRepliesTo(String rootCommentId) {
    final root = commentById(rootCommentId);

    if (root == null || root.isReply) {
      return const <PostComment>[];
    }

    final childrenByParent = <String, List<PostComment>>{};

    for (final comment in _comments) {
      if (comment.postType != root.postType ||
          comment.postId != root.postId) {
        continue;
      }

      final parentId = comment.parentCommentId;

      if (parentId != null) {
        childrenByParent
            .putIfAbsent(parentId, () => <PostComment>[])
            .add(comment);
      }
    }

    final visitedIds = <String>{root.id};
    final pendingIds = <String>[root.id];
    final replies = <PostComment>[];

    for (int index = 0; index < pendingIds.length; index++) {
      final children =
          childrenByParent[pendingIds[index]] ?? const <PostComment>[];

      for (final child in children) {
        if (visitedIds.add(child.id)) {
          replies.add(child);
          pendingIds.add(child.id);
        }
      }
    }

    return _sorted(replies);
  }

  /// Counts visible comments and replies, excluding deleted placeholders.
  int commentCountFor({
    required CommentPostType postType,
    required String postId,
  }) {
    return _comments.where(
      (comment) =>
          comment.postType == postType &&
          comment.postId == postId &&
          !comment.isDeleted,
    ).length;
  }

  String? addComment({
    required AppUser author,
    required CommentPostType postType,
    required String postId,
    required String text,
    String? parentCommentId,
    String? attachedCatchId,
  }) {
    final postError = _validatePost(postType, postId);

    if (postError != null) {
      return postError;
    }

    final textError = _validateText(text);

    if (textError != null) {
      return textError;
    }

    PostComment? parent;

    if (parentCommentId != null) {
      parent = commentById(parentCommentId);

      if (parent == null ||
          parent.postType != postType ||
          parent.postId != postId) {
        return 'The comment you are replying to is unavailable.';
      }

      if (parent.isDeleted) {
        return 'You cannot reply to a deleted comment.';
      }

      // Replies may answer either a top-level comment or another reply.
    }

    final attachmentError = _validateAttachment(
      author: author,
      postType: postType,
      attachedCatchId: attachedCatchId,
    );

    if (attachmentError != null) {
      return attachmentError;
    }

    final comment = PostComment(
      id: 'comment_${_nextCommentNumber++}',
      authorId: author.id,
      postType: postType,
      postId: postId,
      text: text.trim(),
      createdAt: DateTime.now(),
      parentCommentId: parentCommentId,
      attachedCatchId: attachedCatchId,
    );

    _comments.add(comment);

    _notifyRecipients(
      author: author,
      comment: comment,
      parent: parent,
    );

    notifyListeners();
    return null;
  }

  /// Pass null for attachedCatchId to remove an existing attachment.
  String? updateComment({
    required AppUser author,
    required String commentId,
    required String text,
    required String? attachedCatchId,
  }) {
    final index = _indexOf(commentId);

    if (index == -1 || _comments[index].isDeleted) {
      return 'This comment is no longer available.';
    }

    final current = _comments[index];

    if (current.authorId != author.id) {
      return 'You can only edit your own comments.';
    }

    final postError = _validatePost(
      current.postType,
      current.postId,
    );

    if (postError != null) {
      return postError;
    }

    final textError = _validateText(text);

    if (textError != null) {
      return textError;
    }

    final attachmentError = _validateAttachment(
      author: author,
      postType: current.postType,
      attachedCatchId: attachedCatchId,
    );

    if (attachmentError != null) {
      return attachmentError;
    }

    if (current.text == text.trim() &&
        current.attachedCatchId == attachedCatchId) {
      return null;
    }

    _comments[index] = current.copyWith(
      text: text.trim(),
      attachedCatchId: attachedCatchId,
      clearAttachedCatch: attachedCatchId == null,
      editedAt: DateTime.now(),
    );

    notifyListeners();
    return null;
  }

  /// Removes content while preserving the comment's place in the thread.
  ///
  /// Existing replies, including deeper responses, remain connected.
  String? deleteComment({
    required AppUser author,
    required String commentId,
  }) {
    final index = _indexOf(commentId);

    if (index == -1 || _comments[index].isDeleted) {
      return 'This comment is no longer available.';
    }

    final current = _comments[index];

    if (current.authorId != author.id) {
      return 'You can only delete your own comments.';
    }

    _comments[index] = current.copyWith(
      text: '',
      clearAttachedCatch: true,
      isDeleted: true,
    );

    notifyListeners();
    return null;
  }

  String? _validatePost(
    CommentPostType postType,
    String postId,
  ) {
    switch (postType) {
      case CommentPostType.catchListing:
        final listing = _catchesProvider.listingById(postId);

        if (listing == null) {
          return 'This catch listing is no longer available.';
        }

        if (listing.isUnavailable) {
          return 'This listing is not accepting new comments.';
        }

        return null;

      case CommentPostType.buyerRequest:
        final request = _buyerRequestsProvider.requestById(postId);

        if (request == null) {
          return 'This buyer request is no longer available.';
        }

        if (!request.isOpen) {
          return 'This buyer request is closed.';
        }

        return null;
    }
  }

  String? _validateText(String text) {
    if (text.trim().isEmpty) {
      return 'Enter your comment.';
    }

    if (text.trim().length > maxCommentLength) {
      return 'Keep your comment within $maxCommentLength characters.';
    }

    return null;
  }

  String? _validateAttachment({
    required AppUser author,
    required CommentPostType postType,
    required String? attachedCatchId,
  }) {
    if (attachedCatchId == null) {
      return null;
    }

    if (postType != CommentPostType.buyerRequest ||
        !author.isFisherman) {
      return 'Only fishermen can attach catches to buyer requests.';
    }

    final listing = _catchesProvider.listingById(attachedCatchId);

    if (listing == null || listing.fishermanId != author.id) {
      return 'Choose one of your own catch listings.';
    }

    if (!listing.canOrder) {
      return 'Choose a catch with available quantity.';
    }

    return null;
  }

  void _notifyRecipients({
    required AppUser author,
    required PostComment comment,
    required PostComment? parent,
  }) {
    final String? postOwnerId;
    final String postName;

    switch (comment.postType) {
      case CommentPostType.catchListing:
        final listing = _catchesProvider.listingById(comment.postId);
        postOwnerId = listing?.fishermanId;
        postName = listing?.fishName ?? 'your catch';
        break;

      case CommentPostType.buyerRequest:
        final request =
            _buyerRequestsProvider.requestById(comment.postId);
        postOwnerId = request?.buyerId;
        postName = request?.fishName ?? 'your request';
        break;
    }

    // Notify the post owner and the exact person being answered.
    // Avoid duplicate recipients and do not notify the sender.
    final recipients = <String>{
      ?postOwnerId,
      ?parent?.authorId,
    }..remove(author.id);

    for (final recipientId in recipients) {
      final isReplyRecipient =
          parent != null && recipientId == parent.authorId;

      final isCatchQuestion =
          parent == null &&
          comment.postType == CommentPostType.catchListing;

      _notificationsProvider.addNotification(
        recipientId: recipientId,
        type: isCatchQuestion
            ? NotificationType.catchQuestion
            : NotificationType.commentReply,
        title: isReplyRecipient
            ? 'New reply to your comment'
            : isCatchQuestion
                ? 'New question on your catch'
                : 'New response on your post',
        message: isReplyRecipient
            ? '${author.fullName} replied to your comment '
                'on the $postName post.'
            : '${author.fullName} commented on '
                'your $postName post.',
        destination:
            comment.postType == CommentPostType.catchListing
                ? NotificationDestination.catchListing
                : NotificationDestination.buyerRequest,
        targetId: comment.postId,
        relatedCommentId: comment.id,
      );
    }
  }

  int _indexOf(String commentId) {
    return _comments.indexWhere(
      (comment) => comment.id == commentId,
    );
  }

  List<PostComment> _sorted(Iterable<PostComment> comments) {
    final result = comments.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return List<PostComment>.unmodifiable(result);
  }
}