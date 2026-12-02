
/// One private text message exchanged between a buyer and a fisherman.
/// Account roles, permissions and storage are handled by the provider.
class ChatMessage {
  ChatMessage({
    required String id,
    required String senderId,
    required String recipientId,
    required String text,
    required this.sentAt,
    this.readAt,
  })  : id = id.trim(),
        senderId = senderId.trim(),
        recipientId = recipientId.trim(),
        text = text.trim() {
    if (this.id.isEmpty ||
        this.senderId.isEmpty ||
        this.recipientId.isEmpty) {
      throw ArgumentError(
        'Message and participant IDs are required.',
      );
    }

    if (this.senderId == this.recipientId) {
      throw ArgumentError(
        'A user cannot send a message to themselves.',
      );
    }

    if (this.text.isEmpty ||
        this.text.runes.length > maxTextLength) {
      throw ArgumentError(
        'A message must contain 1 to $maxTextLength characters.',
      );
    }

    final readTime = readAt;

    if (readTime != null && readTime.isBefore(sentAt)) {
      throw ArgumentError(
        'Read time cannot precede the sent time.',
      );
    }
  }

  static const int maxTextLength = 1000;

  // ==========================================================
  // MESSAGE INFORMATION
  // ==========================================================

  final String id;
  final String senderId;
  final String recipientId;
  final String text;
  final DateTime sentAt;
  final DateTime? readAt;

  // ==========================================================
  // MESSAGE STATUS AND PARTICIPANTS
  // ==========================================================

  bool get isRead => readAt != null;

  bool isSentBy(String userId) => senderId == userId;

  bool isReceivedBy(String userId) =>
      recipientId == userId;

  bool involves(String userId) =>
      isSentBy(userId) || isReceivedBy(userId);

  /// Matches messages in either direction between two accounts.
  bool belongsToConversation(
    String firstUserId,
    String secondUserId,
  ) =>
      (senderId == firstUserId &&
          recipientId == secondUserId) ||
      (senderId == secondUserId &&
          recipientId == firstUserId);

  /// Returns the other participant, or null for an unrelated account.
  String? otherParticipantId(String userId) {
    if (isSentBy(userId)) return recipientId;
    if (isReceivedBy(userId)) return senderId;

    return null;
  }

  // ==========================================================
  // READ STATUS UPDATE
  // ==========================================================

  /// Returns a read copy; preserves the first read time.
  /// The provider must verify that the acting account is the recipient.
  ChatMessage markAsRead({DateTime? at}) {
    if (isRead) return this;

    return ChatMessage(
      id: id,
      senderId: senderId,
      recipientId: recipientId,
      text: text,
      sentAt: sentAt,
      readAt: at ?? DateTime.now(),
    );
  }

  // ==========================================================
  // JSON SERIALIZATION
  // ==========================================================

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'recipientId': recipientId,
        'text': text,
        'sentAt': sentAt.toUtc().toIso8601String(),
        'readAt': readAt?.toUtc().toIso8601String(),
      };

  factory ChatMessage.fromJson(
    Map<String, dynamic> json,
  ) {
    final readAt = json['readAt'] as String?;

    return ChatMessage(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      recipientId: json['recipientId'] as String,
      text: json['text'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
      readAt: readAt == null
          ? null
          : DateTime.parse(readAt),
    );
  }
}
