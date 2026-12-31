import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import '../repositories/repository.dart';
import 'auth_provider.dart';
import 'notifications_provider.dart';

/// Manages private conversations during the current session.
///
/// Account checks use the currently logged-in user.
class MessagesProvider extends ChangeNotifier {
  MessagesProvider({
    required this._conversations,
    required this._messages,
    required this._authProvider,
    required this._notificationsProvider,
  });

  final AuthProvider _authProvider;
  final NotificationsProvider _notificationsProvider;

  final Repository<ChatConversation> _conversations;
  final Repository<ChatMessage> _messages;

  static const int maxMessageLength = 2000;

  /// Starts a conversation or reuses the existing account pair.
  ///
  /// The calling screen should catch errors and display feedback.
  ChatConversation startConversation({required String recipientId}) {
    final sender = _authProvider.currentUser;

    if (sender == null) {
      throw StateError('Log in before starting a conversation.');
    }

    if (sender.id == recipientId) {
      throw ArgumentError('You cannot start a conversation with yourself.');
    }

    if (_authProvider.userById(recipientId) == null) {
      throw ArgumentError('This account is no longer available.');
    }

    for (final conversation in _conversations.values) {
      if (conversation.connectsUsers(sender.id, recipientId)) {
        return conversation;
      }
    }

    final conversation = ChatConversation(
      id: _conversations.nextId(),
      firstParticipantId: sender.id,
      secondParticipantId: recipientId,
      createdAt: DateTime.now(),
    );

    _conversations.add(conversation);
    notifyListeners();

    return conversation;
  }

  /// Returns the conversation only when the current user participates.
  ChatConversation? conversationById(String conversationId) {
    final user = _authProvider.currentUser;

    if (user == null) {
      return null;
    }

    final conversation = _conversations.find(conversationId);
    return conversation != null && conversation.involvesUser(user.id)
        ? conversation
        : null;
  }

  /// Lists the current account's conversations, most recently active first.
  List<ChatConversation> conversationsForCurrentUser() {
    final user = _authProvider.currentUser;

    if (user == null) {
      return const <ChatConversation>[];
    }

    final result = _conversations.values
        .where((conversation) => conversation.involvesUser(user.id))
        .toList();

    result.sort((a, b) => _lastActivityFor(b).compareTo(_lastActivityFor(a)));

    return List<ChatConversation>.unmodifiable(result);
  }

  /// Returns messages in sending order, oldest first.
  List<ChatMessage> messagesFor(String conversationId) {
    if (conversationById(conversationId) == null) {
      return const <ChatMessage>[];
    }

    // Messages are appended when sent, preserving their sequence.
    return List<ChatMessage>.unmodifiable(
      _messages.values.where(
        (message) => message.conversationId == conversationId,
      ),
    );
  }

  ChatMessage? lastMessageFor(String conversationId) {
    if (conversationById(conversationId) == null) {
      return null;
    }

    return _lastMessageIn(conversationId);
  }

  int unreadCountForConversation(String conversationId) {
    final user = _authProvider.currentUser;

    if (user == null || conversationById(conversationId) == null) {
      return 0;
    }

    return _messages.values
        .where(
          (message) =>
              message.conversationId == conversationId &&
              message.recipientId == user.id &&
              message.isUnread,
        )
        .length;
  }

  int get totalUnreadCount {
    final user = _authProvider.currentUser;

    if (user == null) {
      return 0;
    }

    return _messages.values
        .where((message) => message.recipientId == user.id && message.isUnread)
        .length;
  }

  /// Returns null on success or an error message on failure.
  String? sendMessage({required String conversationId, required String text}) {
    final sender = _authProvider.currentUser;

    if (sender == null) {
      return 'Log in before sending a message.';
    }

    final conversation = conversationById(conversationId);

    if (conversation == null) {
      return 'This conversation is unavailable for your account.';
    }

    final cleanedText = text.trim();

    if (cleanedText.isEmpty) {
      return 'Enter your message.';
    }

    if (cleanedText.length > maxMessageLength) {
      return 'Keep your message within $maxMessageLength characters.';
    }

    final recipientId = conversation.otherParticipantId(sender.id);

    if (recipientId == null || _authProvider.userById(recipientId) == null) {
      return 'The recipient is no longer available.';
    }

    final message = ChatMessage(
      id: _messages.nextId(),
      conversationId: conversation.id,
      senderId: sender.id,
      recipientId: recipientId,
      text: cleanedText,
      createdAt: DateTime.now(),
    );

    _messages.add(message);

    // Always record notification history, regardless of banner settings.
    _notificationsProvider.addNotification(
      recipientId: recipientId,
      type: NotificationType.privateMessage,
      title: 'New private message',
      message: '${sender.fullName} sent you a private message.',
      destination: NotificationDestination.conversation,
      targetId: conversation.id,
    );

    notifyListeners();
    return null;
  }

  /// Marks incoming messages and their conversation alerts as read.
  ///
  /// The chat screen should call this when the conversation is visible.
  void markConversationRead(String conversationId) {
    final user = _authProvider.currentUser;

    if (user == null || conversationById(conversationId) == null) {
      return;
    }

    final now = DateTime.now();
    bool messagesChanged = false;

    for (final message in _messages.values.toList()) {
      if (message.conversationId == conversationId &&
          message.recipientId == user.id &&
          message.isUnread) {
        _messages.update(message.copyWith(readAt: now));
        messagesChanged = true;
      }
    }

    final alerts = _notificationsProvider.notificationsFor(
      user.id,
      unreadOnly: true,
    );

    for (final alert in alerts) {
      if (alert.type == NotificationType.privateMessage &&
          alert.destination == NotificationDestination.conversation &&
          alert.targetId == conversationId) {
        _notificationsProvider.setReadStatus(
          userId: user.id,
          notificationId: alert.id,
          isRead: true,
        );
      }
    }

    if (messagesChanged) {
      notifyListeners();
    }
  }

  ChatMessage? _lastMessageIn(String conversationId) {
    ChatMessage? latest;
    for (final message in _messages.values) {
      if (message.conversationId == conversationId) latest = message;
    }
    return latest;
  }

  DateTime _lastActivityFor(ChatConversation conversation) {
    return _lastMessageIn(conversation.id)?.createdAt ?? conversation.createdAt;
  }
}
