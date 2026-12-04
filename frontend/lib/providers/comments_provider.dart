import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/catch_comment.dart';
import 'auth_provider.dart';
import 'catches_provider.dart';
import 'notifications_provider.dart';

/// Shared public catch discussions for the current running prototype.
/// Create once at the app root and dispose before CatchesProvider.
class CommentsProvider extends ChangeNotifier {
  CommentsProvider({
    required this._authProvider,
    required this._catchesProvider,
    this._notificationsProvider,
  }) {
    // CatchesProvider already forwards authentication changes. Listening to
    // it also lets us remove discussions when their catch is deleted.
    _catchesProvider.addListener(_onCatchesChanged);
  }

  final AuthProvider _authProvider;
  final CatchesProvider _catchesProvider;
  final NotificationsProvider? _notificationsProvider;
  final List<CatchComment> _comments = [];
  int _nextCommentNumber = 1;

  void _onCatchesChanged() {
    _comments.removeWhere(
      (comment) => _catchesProvider.listingById(comment.listingId) == null,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _catchesProvider.removeListener(_onCatchesChanged);
    super.dispose();
  }

  /// Public discussions are accessible to signed-in accounts.
  bool canViewDiscussion(String listingId) =>
      _authProvider.currentUser != null &&
      _catchesProvider.listingById(listingId) != null;

  /// Buyers and the listing's owner can participate. Existing discussions
  /// remain accessible when a catch is sold out or temporarily paused.
  bool canComment(String listingId) {
    final user = _authProvider.currentUser;
    final listing = _catchesProvider.listingById(listingId);
    if (user == null || listing == null) return false;

    return user.isBuyer ||
        (user.isFisherman && listing.belongsTo(user.id));
  }

  /// All comments for one catch, in chronological insertion order.
  /// The returned snapshot cannot be modified by a screen.
  List<CatchComment> commentsForListing(String listingId) {
    if (!canViewDiscussion(listingId)) return const [];

    return List<CatchComment>.unmodifiable(
      _comments.where((comment) => comment.belongsToListing(listingId)),
    );
  }

  /// Original comments only; use repliesTo to build the nested thread.
  List<CatchComment> topLevelComments(String listingId) =>
      List<CatchComment>.unmodifiable(
        commentsForListing(listingId).where((comment) => comment.isTopLevel),
      );

  CatchComment? commentById(String commentId) {
    final index = _indexOf(commentId);
    if (index == -1) return null;

    final comment = _comments[index];
    return canViewDiscussion(comment.listingId) ? comment : null;
  }

  /// Direct replies only. Each reply may itself have child replies.
  List<CatchComment> repliesTo(String commentId) {
    final parent = commentById(commentId);
    if (parent == null) return const [];

    return List<CatchComment>.unmodifiable(
      _comments.where(
        (comment) =>
            comment.belongsToListing(parent.listingId) &&
            comment.isReplyTo(parent.id),
      ),
    );
  }

  int commentCount(String listingId) => commentsForListing(listingId).length;

  int replyCount(String commentId) => repliesTo(commentId).length;

  /// The listing owner does not automatically own other users' comments.
  bool canEditComment(String commentId) {
    final user = _authProvider.currentUser;
    final comment = commentById(commentId);
    return user != null && comment != null && comment.isWrittenBy(user.id);
  }

  /// Do not silently delete replies written by other participants.
  bool canDeleteComment(String commentId) =>
      canEditComment(commentId) && repliesTo(commentId).isEmpty;

  /// Returns null on success, or a validation message on failure.
  /// Omit parentCommentId for an original comment. Supply a valid parent ID
  /// from the same listing to post a reply at any thread depth.
  String? addComment({
    required String listingId,
    required String text,
    String? parentCommentId,
  }) {
    final user = _authProvider.currentUser;
    if (user == null) return 'Log in before posting a comment.';

    final catchId = listingId.trim();
    final listing = _catchesProvider.listingById(catchId);
    if (listing == null) {
      return 'This catch listing is no longer available.';
    }
    if (!canComment(catchId)) {
      return 'Only buyers and the listing owner can join this discussion.';
    }

    final content = text.trim();
    final error = _validateText(content);
    if (error != null) return error;

    final parentId = parentCommentId?.trim();
    CatchComment? parent;
    if (parentId != null) {
      parent = commentById(parentId);
      if (parent == null || !parent.belongsToListing(catchId)) {
        return 'The comment you are replying to is no longer available.';
      }
    }

    final now = DateTime.now();
    final createdAt =
        _comments.isNotEmpty && now.isBefore(_comments.last.createdAt)
            ? _comments.last.createdAt
            : now;
    final comment = CatchComment(
      id: 'comment_${_nextCommentNumber++}',
      listingId: catchId,
      authorId: user.id,
      authorName: user.fullName,
      text: content,
      createdAt: createdAt,
      parentCommentId: parentId,
    );

    _comments.add(comment);
    _notifyCommentRecipient(
      comment: comment,
      recipientId: parent?.authorId ?? listing.fishermanId,
      fishName: listing.fishName,
    );
    notifyListeners();
    return null;
  }

  /// Publishes one alert to the listing owner or direct parent author.
  /// A successful comment is retained even if notification validation fails.
  void _notifyCommentRecipient({
    required CatchComment comment,
    required String recipientId,
    required String fishName,
  }) {
    final provider = _notificationsProvider;
    if (provider == null || recipientId == comment.authorId) return;

    final recipient = _authProvider.userById(recipientId);
    if (recipient == null) return;

    final isReply = comment.isReply;
    final error = provider.createNotification(
      recipientId: recipient.id,
      type: isReply
          ? AppNotificationType.commentReply
          : AppNotificationType.catchComment,
      title: isReply ? 'Comment reply' : 'New catch comment',
      message: isReply
          ? '${comment.authorName} replied to your comment on $fishName.'
          : '${comment.authorName} commented on your $fishName listing.',
      targetId: comment.listingId,
    );

    if (error != null && kDebugMode) {
      debugPrint('Comment notification was not created: $error');
    }
  }

  /// Updates only the authenticated author's comment, preserving its thread.
  String? editComment({required String commentId, required String text}) {
    if (!canEditComment(commentId)) {
      return 'Comment not found or permission denied.';
    }

    final content = text.trim();
    final error = _validateText(content);
    if (error != null) return error;

    final index = _indexOf(commentId);
    final current = _comments[index];
    if (content == current.text) return null;

    final now = DateTime.now();
    final minimumTime = current.editedAt ?? current.createdAt;
    _comments[index] = current.withEditedText(
      content,
      at: now.isBefore(minimumTime) ? minimumTime : now,
    );
    notifyListeners();
    return null;
  }

  /// Removes an author's own comment only when it has no child replies.
  /// This preserves the integrity of public conversations.
  String? deleteComment(String commentId) {
    if (!canEditComment(commentId)) {
      return 'Comment not found or permission denied.';
    }
    if (!canDeleteComment(commentId)) {
      return 'This comment has replies and cannot be deleted.';
    }

    _comments.removeAt(_indexOf(commentId));
    notifyListeners();
    return null;
  }

  int _indexOf(String commentId) =>
      _comments.indexWhere((comment) => comment.id == commentId);

  String? _validateText(String text) {
    if (text.isEmpty) return 'Enter a comment.';
    if (text.runes.length > CatchComment.maxTextLength) {
      return 'Comments cannot exceed ${CatchComment.maxTextLength} characters.';
    }
    return null;
  }
}
