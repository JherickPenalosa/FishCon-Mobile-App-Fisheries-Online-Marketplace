/// Identifies the type of post containing a public comment.
enum CommentPostType {
  catchListing,
  buyerRequest,
}

/// A public comment or reply on a FishCon post.
///
/// Comments do not create orders or reserve catch quantities.
class PostComment {
  const PostComment({
    required this.id,
    required this.authorId,
    required this.postType,
    required this.postId,
    required this.text,
    required this.createdAt,
    this.parentCommentId,
    this.attachedCatchId,
    this.editedAt,
    this.isDeleted = false,
  });

  final String id;

  /// Retrieves the author's latest name and profile information.
  final String authorId;

  final CommentPostType postType;

  /// ID of the catch listing or buyer request.
  final String postId;

  final String text;
  final DateTime createdAt;

  /// Null for a top-level comment.
  ///
  /// For replies, this identifies the comment being answered.
  final String? parentCommentId;

  /// Optional link to a fisherman's published catch.
  ///
  /// This stores the listing ID rather than a copy of its details.
  final String? attachedCatchId;

  final DateTime? editedAt;

  /// Allows a deleted comment to retain its position in a reply thread.
  final bool isDeleted;

  bool get isReply => parentCommentId != null;

  bool get isEdited => editedAt != null && !isDeleted;

  bool get hasAttachedCatch {
    return !isDeleted &&
        attachedCatchId != null &&
        attachedCatchId!.trim().isNotEmpty;
  }

  String get displayText {
    return isDeleted ? 'This comment was deleted.' : text;
  }

  /// Preserves the author, parent, post, and creation time.
  ///
  /// Set clearAttachedCatch to true to remove an existing attachment.
  PostComment copyWith({
    String? text,
    String? attachedCatchId,
    bool clearAttachedCatch = false,
    DateTime? editedAt,
    bool? isDeleted,
  }) {
    return PostComment(
      id: id,
      authorId: authorId,
      postType: postType,
      postId: postId,
      text: text ?? this.text,
      createdAt: createdAt,
      parentCommentId: parentCommentId,
      attachedCatchId: clearAttachedCatch
          ? null
          : attachedCatchId ?? this.attachedCatchId,
      editedAt: editedAt ?? this.editedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}