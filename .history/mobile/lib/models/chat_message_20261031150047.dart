/// One private text message between two FishCon accounts.
///
/// Messages are separate from public post comments.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.recipientId,
    required this.text,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String conversationId;

  final String senderId;
  final String recipientId;

  final String text;
  final DateTime createdAt;

  /// Set when the recipient views the message.
  final DateTime? readAt;

  bool get isRead => readAt != null;

  bool get isUnread => !isRead;

  bool isSentBy(String userId) {
    return senderId == userId;
  }

  bool isReceivedBy(String userId) {
    return recipientId == userId;
  }

  bool involvesUser(String userId) {
    return senderId == userId || recipientId == userId;
  }

  /// Preserves the message content and participants.
  ///
  /// Once read, the original read timestamp remains unchanged.
  ChatMessage copyWith({
    DateTime? readAt,
  }) {
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      recipientId: recipientId,
      text: text,
      createdAt: createdAt,
      readAt: this.readAt ?? readAt,
    );
  }
}