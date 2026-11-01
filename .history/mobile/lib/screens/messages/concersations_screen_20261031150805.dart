import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/chat_conversation.dart';
import '../../models/chat_message.dart';
import '../../providers/auth_provider.dart';
import '../../providers/messages_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';
import 'chat_screen.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() =>
      _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _searchController = TextEditingController();

  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _query = '';
    });
  }

  String _timeLabel(DateTime value) {
    final local = value.toLocal();
    final now = DateTime.now();

    final isToday = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;

    if (isToday) {
      return TimeOfDay.fromDateTime(local).format(context);
    }

    return '${local.day}/${local.month}/${local.year}';
  }

  void _openConversation(ChatConversation conversation) {
    FocusScope.of(context).unfocus();

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(
          conversationId: conversation.id,
        ),
      ),
    );
  }

  Widget _avatar(AppUser? participant) {
    if (participant != null &&
        participant.photoPath.trim().isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: 44,
          height: 44,
          child: CatchPhoto(
            path: participant.photoPath,
            semanticLabel: '${participant.fullName} profile photo',
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.selectedBackground,
      foregroundColor: AppColors.primary,
      child: Text(
        participant?.initials ?? '?',
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _conversationCard({
    required ChatConversation conversation,
    required AppUser? participant,
    required ChatMessage? lastMessage,
    required String accountId,
    required int unreadCount,
  }) {
    final hasUnread = unreadCount > 0;

    final preview = lastMessage == null
        ? 'No messages yet'
        : lastMessage.isSentBy(accountId)
            ? 'You: ${lastMessage.text}'
            : lastMessage.text;

    return Padding(
      key: ValueKey(conversation.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: hasUnread
            ? AppColors.selectedBackground
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: hasUnread
                ? AppColors.primary
                : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openConversation(conversation),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _avatar(participant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        participant?.fullName ?? 'Profile unavailable',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: hasUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                      if (participant != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          participant.role.label,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasUnread
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _timeLabel(
                          lastMessage?.createdAt ??
                              conversation.createdAt,
                        ),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasUnread) ...[
                  const SizedBox(width: 8),
                  Semantics(
                    label: '$unreadCount unread messages',
                    child: ExcludeSemantics(
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState({
    required bool hasConversations,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 48,
      ),
      child: Column(
        children: [
          Text(
            hasConversations
                ? 'No matching conversations'
                : 'No conversations yet',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hasConversations
                ? 'Try another name.'
                : 'Use Message Fisherman or Message Buyer '
                    'from a post or order to start a conversation.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (_query.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: _clearSearch,
              child: const Text('Clear Search'),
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
    final conversations = provider.conversationsForCurrentUser();
    final search = _query.trim().toLowerCase();

    final visibleConversations = conversations.where((conversation) {
      if (search.isEmpty) {
        return true;
      }

      final otherId = conversation.otherParticipantId(user.id);
      final participant = otherId == null
          ? null
          : auth.userById(otherId);

      return participant != null &&
          (participant.fullName.toLowerCase().contains(search) ||
              participant.businessName.toLowerCase().contains(search));
    }).toList();

    return Scaffold(
      appBar: FishConAppBar(
        title: 'Messages',
        showBackButton: true,
        onSettingsPressed: () {
          AccountShell.openSettings(context);
        },
        onNotificationsPressed: () {
          AccountShell.openNotifications(context);
        },
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView.builder(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              itemCount: visibleConversations.isEmpty
                  ? 2
                  : visibleConversations.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Your private conversations',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Coordinate catch availability, orders, '
                        'and pickup directly.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                          });
                        },
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                        },
                        decoration: InputDecoration(
                          hintText: 'Search name or business',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: _clearSearch,
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${provider.totalUnreadCount} unread '
                        '${provider.totalUnreadCount == 1 ? 'message' : 'messages'}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }

                if (visibleConversations.isEmpty) {
                  return _emptyState(
                    hasConversations: conversations.isNotEmpty,
                  );
                }

                final conversation = visibleConversations[index - 1];
                final otherId =
                    conversation.otherParticipantId(user.id);

                final participant = otherId == null
                    ? null
                    : auth.userById(otherId);

                return _conversationCard(
                  conversation: conversation,
                  participant: participant,
                  lastMessage: provider.lastMessageFor(
                    conversation.id,
                  ),
                  accountId: user.id,
                  unreadCount: provider.unreadCountForConversation(
                    conversation.id,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}