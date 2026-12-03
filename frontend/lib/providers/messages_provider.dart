import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import 'auth_provider.dart';
import 'notifications_provider.dart';

/// Shared, session-only private messages. Create once at the app root.
class MessagesProvider extends ChangeNotifier {
  MessagesProvider({
    required this._authProvider,
    this._notificationsProvider,
  }) {
    _authProvider.addListener(_onAccountChanged);
  }

  final AuthProvider _authProvider;

  // Optional until the shared notification provider is wired at the app root.
  final NotificationsProvider? _notificationsProvider;
  final List<ChatMessage> _messages = [];
  int _nextMessageNumber = 1;

  void _onAccountChanged() => notifyListeners();

  @override
  void dispose() {
    _authProvider.removeListener(_onAccountChanged);
    super.dispose();
  }

  /// Returns an eligible conversation partner for the current account.
  /// Same-role accounts and self-messaging are not permitted.
  AppUser? participantById(String participantId) {
    final user = _authProvider.currentUser;
    if (user == null) return null;

    final participant = _authProvider.userById(participantId.trim());
    if (participant == null || participant.id == user.id) return null;

    final allowed = (user.isBuyer && participant.isFisherman) ||
        (user.isFisherman && participant.isBuyer);

    return allowed ? participant : null;
  }

  bool canMessage(String participantId) =>
      participantById(participantId) != null;

  /// Inbox summaries, newest conversation first.
  List<Conversation> get conversations {
    final user = _authProvider.currentUser;
    if (user == null) return const [];

    final latestByParticipant = <String, ChatMessage>{};
    final unreadByParticipant = <String, int>{};

    // Reverse insertion order preserves newest-first order, even if
    // multiple messages share a timestamp.
    for (final message in _messages.reversed) {
      final participantId = message.otherParticipantId(user.id);
      if (participantId == null) continue;

      latestByParticipant.putIfAbsent(participantId, () => message);

      if (message.isReceivedBy(user.id) && !message.isRead) {
        unreadByParticipant.update(participantId, (count) => count + 1,
            ifAbsent: () => 1);
      }
    }

    final result = <Conversation>[];
    for (final entry in latestByParticipant.entries) {
      final participant = participantById(entry.key);
      if (participant == null) continue;

      result.add(Conversation(
        currentUserId: user.id,
        participantId: participant.id,
        participantName: participant.fullName,
        participantIsFisherman: participant.isFisherman,
        latestMessage: entry.value,
        unreadCount: unreadByParticipant[participant.id] ?? 0,
      ));
    }

    return List<Conversation>.unmodifiable(result);
  }

  /// Chronological message history for the current account and partner.
  List<ChatMessage> messagesWith(String participantId) {
    final user = _authProvider.currentUser;
    final participant = participantById(participantId);
    if (user == null || participant == null) return const [];

    return List<ChatMessage>.unmodifiable(_messages.where(
      (message) => message.belongsToConversation(user.id, participant.id),
    ));
  }

  /// Counts only unread messages addressed to the current account.
  int get totalUnreadCount {
    return conversations.fold<int>(
      0,
      (total, conversation) => total + conversation.unreadCount,
    );
  }

  int unreadCountWith(String participantId) {
    final user = _authProvider.currentUser;
    if (user == null) return 0;

    return messagesWith(participantId)
        .where((message) => message.isReceivedBy(user.id) && !message.isRead)
        .length;
  }

  /// Returns null on success or a validation message on failure.
  /// The sender is always determined from the authenticated account.
  String? sendMessage({
    required String recipientId,
    required String text,
  }) {
    final sender = _authProvider.currentUser;
    if (sender == null) return 'Log in before sending a message.';

    final recipient = participantById(recipientId);
    if (recipient == null) {
      return 'Messages are only allowed between buyers and fishermen.';
    }

    final content = text.trim();
    if (content.isEmpty) return 'Enter a message.';
    if (content.runes.length > ChatMessage.maxTextLength) {
      return 'Messages cannot exceed ${ChatMessage.maxTextLength} characters.';
    }

    final now = DateTime.now();
    // Keep session message ordering stable if the device clock moves back.
    final sentAt = _messages.isNotEmpty && now.isBefore(_messages.last.sentAt)
        ? _messages.last.sentAt
        : now;

    _messages.add(ChatMessage(
      id: 'message_${_nextMessageNumber++}',
      senderId: sender.id,
      recipientId: recipient.id,
      text: content,
      sentAt: sentAt,
    ));

    _notifyRecipient(sender: sender, recipient: recipient);
    notifyListeners();
    return null;
  }

  /// Publish a recipient-only alert after a successful message send.
  /// Keep private message content out of the notification preview.
  void _notifyRecipient({
    required AppUser sender,
    required AppUser recipient,
  }) {
    final error = _notificationsProvider?.createNotification(
      recipientId: recipient.id,
      type: AppNotificationType.newMessage,
      title: 'New message',
      message: '${sender.fullName} sent you a private message.',
      // The recipient opens a conversation with the original sender.
      targetId: sender.id,
    );
    if (error != null) {
      debugPrint('Message notification was not created: $error');
    }
  }

  /// Marks only incoming messages in this conversation as read.
  /// Call when the chat is actually visible to the recipient.
  /// Returns null on success or a validation message on failure.
  String? markConversationAsRead(String participantId) {
    final user = _authProvider.currentUser;
    final participant = participantById(participantId);
    if (user == null || participant == null) {
      return 'Conversation not found or access denied.';
    }

    final now = DateTime.now();
    var changed = false;

    for (var index = 0; index < _messages.length; index++) {
      final message = _messages[index];
      if (message.senderId != participant.id ||
          !message.isReceivedBy(user.id) ||
          message.isRead) {
        continue;
      }

      final readAt = now.isBefore(message.sentAt) ? message.sentAt : now;
      _messages[index] = message.markAsRead(at: readAt);
      changed = true;
    }

    if (changed) notifyListeners();
    return null;
  }
}
