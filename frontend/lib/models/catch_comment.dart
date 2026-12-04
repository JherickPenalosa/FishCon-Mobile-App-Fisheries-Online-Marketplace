/// An immutable public comment or reply attached to a catch listing.
///
/// The provider must validate the authenticated author, listing existence,
/// parent ownership by the same listing, unique IDs, and edit permissions.
class CatchComment {
  CatchComment({
    required String id,
    required String listingId,
    required String authorId,
    required String authorName,
    required String text,
    required this.createdAt,
    String? parentCommentId,
    this.editedAt,
  }) : id = id.trim(),
       listingId = listingId.trim(),
       authorId = authorId.trim(),
       authorName = authorName.trim(),
       text = text.trim(),
       parentCommentId = parentCommentId?.trim() {
    final requiredFields = <String, String>{
      'id': this.id,
      'listingId': this.listingId,
      'authorId': this.authorId,
      'authorName': this.authorName,
    };

    for (final entry in requiredFields.entries) {
      if (entry.value.isEmpty) {
        throw ArgumentError.value(entry.value, entry.key, 'Cannot be empty.');
      }
    }

    if (this.text.isEmpty || this.text.runes.length > maxTextLength) {
      throw ArgumentError(
        'A comment must contain 1 to $maxTextLength characters.',
      );
    }

    final parentId = this.parentCommentId;
    if (parentId != null && (parentId.isEmpty || parentId == this.id)) {
      throw ArgumentError('A reply requires a valid, different parent ID.');
    }

    final editTime = editedAt;
    if (editTime != null && editTime.isBefore(createdAt)) {
      throw ArgumentError('Edit time cannot precede creation time.');
    }
  }

  static const int maxTextLength = 1000;

  final String id;
  final String listingId;
  final String authorId;

  /// Display-name snapshot. Authorization must use authorId, not this name.
  final String authorName;
  final String text;
  final DateTime createdAt;

  /// Null for a top-level comment; otherwise points to its direct parent.
  final String? parentCommentId;
  final DateTime? editedAt;

  bool get isReply => parentCommentId != null;
  bool get isTopLevel => !isReply;
  bool get isEdited => editedAt != null;

  bool belongsToListing(String catchId) => listingId == catchId;
  bool isWrittenBy(String userId) => authorId == userId;
  bool isReplyTo(String commentId) => parentCommentId == commentId;

  /// Returns a revised copy without changing identity or thread placement.
  /// The provider must check author permissions before calling this method.
  CatchComment withEditedText(String newText, {DateTime? at}) {
    final normalizedText = newText.trim();
    if (normalizedText == text) return this;

    final editTime = at ?? DateTime.now();
    final previousEdit = editedAt;
    if (previousEdit != null && editTime.isBefore(previousEdit)) {
      throw ArgumentError('Edit time cannot precede the previous edit.');
    }

    return CatchComment(
      id: id,
      listingId: listingId,
      authorId: authorId,
      authorName: authorName,
      text: normalizedText,
      createdAt: createdAt,
      parentCommentId: parentCommentId,
      editedAt: editTime,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'listingId': listingId,
    'authorId': authorId,
    'authorName': authorName,
    'text': text,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'parentCommentId': parentCommentId,
    'editedAt': editedAt?.toUtc().toIso8601String(),
  };

  factory CatchComment.fromJson(Map<String, dynamic> json) {
    final editTime = json['editedAt'] as String?;

    return CatchComment(
      id: json['id'] as String,
      listingId: json['listingId'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      parentCommentId: json['parentCommentId'] as String?,
      editedAt: editTime == null ? null : DateTime.parse(editTime),
    );
  }
}
