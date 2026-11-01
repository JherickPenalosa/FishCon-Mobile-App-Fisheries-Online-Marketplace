/// One private conversation between two different FishCon accounts.
///
/// Participants' names and photos are retrieved from their account IDs.
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.firstParticipantId,
    required this.secondParticipantId,
    required this.createdAt,
  });

  final String id;
  final String firstParticipantId;
  final String secondParticipantId;
  final DateTime createdAt;

  bool involvesUser(String userId) {
    return firstParticipantId == userId ||
        secondParticipantId == userId;
  }

  /// Returns the other participant's ID.
  ///
  /// Returns null when the supplied account is not a participant.
  String? otherParticipantId(String userId) {
    if (userId == firstParticipantId) {
      return secondParticipantId;
    }

    if (userId == secondParticipantId) {
      return firstParticipantId;
    }

    return null;
  }

  /// Matches the same account pair regardless of their order.
  ///
  /// The messaging provider will use this to reuse an existing chat.
  bool connectsUsers(String firstUserId, String secondUserId) {
    return (firstParticipantId == firstUserId &&
            secondParticipantId == secondUserId) ||
        (firstParticipantId == secondUserId &&
            secondParticipantId == firstUserId);
  }
}