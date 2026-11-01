import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/chat_message.dart';
import '../../providers/auth_provider.dart';
import '../../providers/messages_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  String? _error;
  String? _lastMessageId;

  bool _afterBuildScheduled = false;
  bool _forceScroll = true;

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.conversationId != widget.conversationId) {
      _messageController.clear();
      _error = null;
      _lastMessageId = null;
      _forceScroll = true;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _timestamp(DateTime value) {
    final local = value.toLocal();
    final time = TimeOfDay.fromDateTime(local).format(context);

    return '${local.day}/${local.month}/${local.year} · $time';
  }

  /// Read updates happen after build, only while this chat is visible.
  void _scheduleAfterBuild(String accountId) {
    if (_afterBuildScheduled) {
      return;
    }

    _afterBuildScheduled = true;
    final conversationId = widget.conversationId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _afterBuildScheduled = false;

      if (!mounted ||
          widget.conversationId != conversationId ||
          context.read<AuthProvider>().currentUser?.id != accountId ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      final provider = context.read<MessagesProvider>();
      final latest = provider.lastMessageFor(conversationId);
      final hasNewMessage = latest?.id != _lastMessageId;

      final nearLatest = !_scrollController.hasClients ||
          _scrollController.offset <= 80;

      final shouldScroll =
          _forceScroll || (hasNewMessage && nearLatest);

      _lastMessageId = latest?.id;
      _forceScroll = false;

      provider.markConversationRead(conversationId);

      if (shouldScroll && _scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final error = context.read<MessagesProvider>().sendMessage(
          conversationId: widget.conversationId,
          text: _messageController.text,
        );

    if (error != null) {
      setState(() {
        _error = error;
      });
      return;
    }

    setState(() {
      _messageController.clear();
      _error = null;
      _forceScroll = true;
    });
  }

  Widget _messageBubble({
    required ChatMessage message,
    required String accountId,
  }) {
    final isMine = message.isSentBy(accountId);

    return Align(
      alignment: isMine
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.85,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isMine
                ? AppColors.selectedBackground
                : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isMine
                  ? AppColors.primary
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                message.text,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _timestamp(message.createdAt),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
              if (isMine) ...[
                const SizedBox(height: 4),
                Text(
                  message.isRead ? 'Read' : 'Sent',
                  style: TextStyle(
                    color: message.isRead
                        ? AppColors.primary
                        : AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _composer({
    required bool canSend,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.divider),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  enabled: canSend,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: MessagesProvider.maxMessageLength,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Write a message',
                    counterText: '',
                  ),
                  onChanged: (_) {
                    setState(() {
                      _error = null;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Send message',
                onPressed: canSend &&
                        _messageController.text.trim().isNotEmpty
                    ? _sendMessage
                    : null,
                color: AppColors.primary,
                disabledColor: AppColors.disabledForeground,
                icon: const Icon(Icons.send_outlined),
              ),
            ],
          ),
          if (!canSend) ...[
            const SizedBox(height: 8),
            const Text(
              'This account is no longer available for messaging.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final provider = context.watch<MessagesProvider>();
    final conversation =
        provider.conversationById(widget.conversationId);

    final otherId = conversation?.otherParticipantId(user.id);
    final otherUser = otherId == null
        ? null
        : auth.userById(otherId);

    final appBar = FishConAppBar(
      title: otherUser?.fullName ?? 'Private Chat',
      showBackButton: true,
      onSettingsPressed: () {
        AccountShell.openSettings(context);
      },
      onNotificationsPressed: () {
        AccountShell.openNotifications(context);
      },
    );

    if (conversation == null) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This conversation is unavailable for your account.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final messages = provider.messagesFor(conversation.id);

    // Register a dependency on whether this route is currently visible.
    final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? false;

    if (isCurrentRoute) {
      _scheduleAfterBuild(user.id);
    }

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.divider,
                      ),
                    ),
                  ),
                  child: Text(
                    otherUser == null
                        ? 'Private conversation'
                        : '${otherUser.role.label} · '
                            '${otherUser.locationLabel}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
                Expanded(
                  child: messages.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'No messages yet.\n'
                              'Start the conversation below.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.all(16),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message =
                                messages[messages.length - 1 - index];

                            return KeyedSubtree(
                              key: ValueKey(message.id),
                              child: _messageBubble(
                                message: message,
                                accountId: user.id,
                              ),
                            );
                          },
                        ),
                ),
                _composer(
                  canSend: otherUser != null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}