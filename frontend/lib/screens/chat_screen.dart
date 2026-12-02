import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_user.dart';
import '../models/chat_message.dart';
import '../providers/auth_provider.dart';
import '../providers/messages_provider.dart';

/// Private conversation inside the authenticated workspace.
/// Mount only the selected chat, or set isActive to false when hidden.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.participantId,
    required this.authProvider,
    required this.messagesProvider,
    required this.onBack,
    this.isActive = true,
  });

  final String participantId;
  final AuthProvider authProvider;
  final MessagesProvider messagesProvider;
  final VoidCallback onBack;
  final bool isActive;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _messageFocus = FocusNode();
  late Listenable _updates;
  String? _viewerId;
  String? _lastMessageId;
  String? _error;
  bool _readScheduled = false;
  bool _scrollScheduled = false;

  @override
  void initState() {
    super.initState();
    _viewerId = widget.authProvider.currentUser?.id;
    _bindUpdates();
  }

  void _bindUpdates() {
    _updates = Listenable.merge([
      widget.authProvider,
      widget.messagesProvider,
    ]);
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authProvider != widget.authProvider ||
        oldWidget.messagesProvider != widget.messagesProvider) {
      _bindUpdates();
    }
    if (oldWidget.participantId != widget.participantId ||
        oldWidget.authProvider != widget.authProvider ||
        oldWidget.messagesProvider != widget.messagesProvider) {
      _viewerId = widget.authProvider.currentUser?.id;
      _lastMessageId = null;
      _error = null;
      _messageController.clear();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  bool get _canAccess =>
      _viewerId != null &&
      widget.authProvider.currentUser?.id == _viewerId &&
      widget.messagesProvider.canMessage(widget.participantId);

  bool get _canRead =>
      mounted &&
      widget.isActive &&
      _canAccess &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  int get _characterCount => _messageController.text.trim().runes.length;

  // Defer provider notifications until after the current build finishes.
  void _scheduleRead() {
    if (_readScheduled || !widget.isActive) return;
    if (widget.messagesProvider.unreadCountWith(widget.participantId) == 0) {
      return;
    }
    _readScheduled = true;
    final participantId = widget.participantId;
    final viewerId = _viewerId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readScheduled = false;
      if (!_canRead ||
          widget.participantId != participantId ||
          _viewerId != viewerId) {
        return;
      }
      widget.messagesProvider.markConversationAsRead(participantId);
    });
  }

  // The reversed list places the newest message at offset zero.
  void _scheduleScroll() {
    if (_scrollScheduled || !widget.isActive) return;
    _scrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollScheduled = false;
      if (!mounted || !widget.isActive || !_scrollController.hasClients) {
        return;
      }
      _scrollController.jumpTo(0);
    });
  }

  void _sendMessage() {
    if (!widget.isActive || !_canAccess) return;
    if (_characterCount == 0 || _characterCount > ChatMessage.maxTextLength) {
      return;
    }

    final error = widget.messagesProvider.sendMessage(
      recipientId: widget.participantId,
      text: _messageController.text.trim(),
    );
    if (!mounted) return;

    setState(() {
      _error = error;
      if (error == null) {
        _messageController.clear();
      }
    });
    if (error == null) {
      _messageFocus.requestFocus();
      _scheduleScroll();
    }
  }

  String _timeLabel(BuildContext context, DateTime value) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(value.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  String _dateLabel(BuildContext context, DateTime value) {
    final date = DateUtils.dateOnly(value.toLocal());
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    if (date == today) return 'Today';
    if (date == yesterday) return 'Yesterday';
    return MaterialLocalizations.of(context).formatFullDate(date);
  }

  Widget _header(AppUser participant) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to messages',
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.selectedBackground,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: FittedBox(
                child: Text(
                  participant.initials,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participant.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  participant.isFisherman ? 'Fisherman' : 'Buyer',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage message, double maxWidth) {
    final mine = message.isSentBy(_viewerId!);
    final time = _timeLabel(context, message.sentAt);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.headerStart : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 5),
            Wrap(
              spacing: 5,
              runSpacing: 3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                if (mine)
                  Tooltip(
                    message: message.isRead ? 'Read' : 'Sent',
                    child: Icon(
                      message.isRead ? Icons.done_all : Icons.done,
                      size: 16,
                      color: message.isRead
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      semanticLabel: message.isRead ? 'Read' : 'Sent',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _history(List<ChatMessage> messages) {
    if (messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chat_bubble_outline, size: 42, color: AppColors.textMuted),
              SizedBox(height: 12),
              Text('Start a conversation', style: TextStyle(fontSize: 20)),
              SizedBox(height: 8),
              Text(
                'Send a message about catches, reservations or pickup arrangements.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 600 ? 12.0 : 24.0;
        final contentWidth = (constraints.maxWidth - padding * 2)
            .clamp(0.0, double.infinity).toDouble();
        final bubbleWidth = (contentWidth * 0.82).clamp(0.0, 560.0).toDouble();
        return ListView.builder(
          controller: _scrollController,
          reverse: true,
          padding: EdgeInsets.symmetric(horizontal: padding, vertical: 16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final position = messages.length - 1 - index;
            final message = messages[position];
            final startsDay = position == 0 ||
                !DateUtils.isSameDay(
                  message.sentAt.toLocal(),
                  messages[position - 1].sentAt.toLocal(),
                );
            return Padding(
              key: ValueKey(message.id),
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (startsDay)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _dateLabel(context, message.sentAt),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  _bubble(message, bubbleWidth),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _composer() {
    final count = _characterCount;
    final tooLong = count > ChatMessage.maxTextLength;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: AppColors.error)),
            const SizedBox(height: 8),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  focusNode: _messageFocus,
                  minLines: 1,
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                    hintText: 'Write a message...',
                    errorText: tooLong ? 'Message is too long.' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 52,
                height: 52,
                child: FilledButton(
                  onPressed: count == 0 || tooLong || !widget.isActive
                      ? null
                      : _sendMessage,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                  ),
                  child: const Icon(Icons.send, semanticLabel: 'Send message'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$count / ${ChatMessage.maxTextLength}',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: tooLong ? AppColors.error : AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _unavailable() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 42, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text('Conversation unavailable'),
            const SizedBox(height: 8),
            const Text(
              'This conversation cannot be accessed by your current account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: widget.onBack, child: const Text('Back')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _updates,
      builder: (context, child) {
        final participant = widget.messagesProvider.participantById(widget.participantId);
        if (!_canAccess || participant == null) return _unavailable();

        final messages = widget.messagesProvider.messagesWith(widget.participantId);
        final latestId = messages.isEmpty ? null : messages.last.id;
        if (latestId != _lastMessageId) {
          _lastMessageId = latestId;
          _scheduleScroll();
        }
        _scheduleRead();

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  _header(participant),
                  Expanded(child: _history(messages)),
                  _composer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
