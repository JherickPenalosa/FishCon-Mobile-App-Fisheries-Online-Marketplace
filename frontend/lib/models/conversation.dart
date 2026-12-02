
import 'chat_message.dart';

/// An inbox preview derived from the messages between two accounts.
///
/// This is scoped to the viewing account. The messages provider builds
/// these previews from the shared message history rather than storing
/// another independent copy of each conversation.
class Conversation {
  Conversation({
    required String currentUserId,
    required String participantId,
    required String participantName,
    required this.participantIsFisherman,
    required this.latestMessage,
    required this.unreadCount,
  })  : currentUserId = currentUserId.trim(),
        participantId = participantId.trim(),
        participantName = participantName.trim() {
    if (this.currentUserId.isEmpty ||
        this.participantId.isEmpty ||
        this.participantName.isEmpty) {
      throw ArgumentError(
        'Conversation participant information is required.',
      );
    }

    if (this.currentUserId == this.participantId) {
      throw ArgumentError('A conversation requires two different accounts.');
    }

    if (!latestMessage.belongsToConversation(
      this.currentUserId,
      this.participantId,
    )) {
      throw ArgumentError(
        'The latest message must belong to this conversation.',
      );
    }

    if (unreadCount < 0) {
      throw ArgumentError.value(
        unreadCount,
        'unreadCount',
        'Cannot be negative.',
      );
    }

    if (latestMessage.isReceivedBy(this.currentUserId) &&
        !latestMessage.isRead &&
        unreadCount == 0) {
      throw ArgumentError(
        'The unread count must include the latest unread message.',
      );
    }
  }

  // ==========================================================
  // CONVERSATION INFORMATION
  // ==========================================================

  final String currentUserId;

  /// The other account in this conversation.
  final String participantId;
  final String participantName;
  final bool participantIsFisherman;

  final ChatMessage latestMessage;

  /// Unread incoming messages for the viewing account only.
  final int unreadCount;

  // ==========================================================
  // COMPUTED VALUES
  // ==========================================================

  /// Stable identifier for both participants, regardless of viewing role.
  /// Length prefixes prevent collisions when IDs contain separators.
  String get id {
    final ids = [currentUserId, participantId]..sort();
    return '${ids[0].length}:${ids[0]}${ids[1].length}:${ids[1]}';
  }

  String get participantRoleLabel =>
      participantIsFisherman ? 'Fisherman' : 'Buyer';

  DateTime get lastActivityAt => latestMessage.sentAt;

  bool get hasUnreadMessages => unreadCount > 0;

  bool get latestMessageIsMine => latestMessage.isSentBy(currentUserId);

  String get previewText =>
      latestMessageIsMine ? 'You: ${latestMessage.text}' : latestMessage.text;
}
