import '../../widgets/harbor_banner.dart';
import '../../widgets/workspace_empty_state.dart';
import '../../widgets/workspace_columns.dart';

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
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _searchController = TextEditingController();

  String? _selected;
  final _chatKey = GlobalKey();
  String _query = '';
  bool _unreadOnly = false;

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

    final isToday =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;

    if (isToday) {
      return TimeOfDay.fromDateTime(local).format(context);
    }

    return '${local.day}/${local.month}/${local.year}';
  }

  void _openConversation(ChatConversation conversation, bool split) {
    FocusScope.of(context).unfocus();

    if (split) {
      setState(() => _selected = conversation.id);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(conversationId: conversation.id),
      ),
    );
  }

  Widget _avatar(AppUser? participant) {
    if (participant != null && participant.photoPath.trim().isNotEmpty) {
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
      backgroundColor: context.fishColors.selectedBackground,
      foregroundColor: context.fishColors.primary,
      child: Text(
        participant?.initials ?? '?',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _conversationCard({
    required ChatConversation conversation,
    required AppUser? participant,
    required ChatMessage? lastMessage,
    required String accountId,
    required int unreadCount,
    required bool split,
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
        color: hasUnread || _selected == conversation.id
            ? context.fishColors.selectedBackground
            : context.fishColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: hasUnread
                ? context.fishColors.primary
                : context.fishColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openConversation(conversation, split),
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
                          style: TextStyle(
                            color: context.fishColors.textMuted,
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
                              ? context.fishColors.textPrimary
                              : context.fishColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _timeLabel(
                          lastMessage?.createdAt ?? conversation.createdAt,
                        ),
                        style: TextStyle(
                          color: context.fishColors.textMuted,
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
                          color: context.fishColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.fishColors.onPrimary,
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

  Widget _emptyState({required bool hasConversations}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 48),
      child: Column(
        children: [
          Icon(
            hasConversations ? Icons.search_off : Icons.forum_outlined,
            size: 42,
            color: context.fishColors.primary,
          ),
          const SizedBox(height: 16),
          Text(
            hasConversations
                ? 'No matching conversations'
                : 'No conversations yet',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            hasConversations
                ? 'Try another name.'
                : 'Use Message Fisherman or Message Buyer '
                      'from a post or order to start a conversation.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.fishColors.textSecondary,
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

    final desktop = WorkspaceColumns.desktop(context);
    final unreadOnly = _unreadOnly;
    final visibleConversations = conversations.where((conversation) {
      if (unreadOnly &&
          provider.unreadCountForConversation(conversation.id) == 0) {
        return false;
      }
      if (search.isEmpty) {
        return true;
      }

      final otherId = conversation.otherParticipantId(user.id);
      final participant = otherId == null ? null : auth.userById(otherId);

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
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final split =
                    desktop &&
                    bounds.maxWidth >= 820 &&
                    bounds.maxHeight >= 560 &&
                    conversations.isNotEmpty &&
                    MediaQuery.textScalerOf(context).scale(14) <= 18;
                final banner = HarborBanner(
                  heading: 'Your private conversations',
                  description:
                      'Discuss availability, prices and pickup directly with ${user.isFisherman ? "buyers" : "fishermen"}.',
                  symbol: Icons.forum_rounded,
                  actions: [
                    FilledButton.icon(
                      onPressed: () => AccountShell.openSettings(context),
                      icon: const Icon(Icons.notifications_outlined, size: 18),
                      label: const Text('Manage message alerts'),
                    ),
                  ],
                );
                final inbox = ListView.builder(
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
                          if (!split) banner,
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
                          if (conversations.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                ChoiceChip(
                                  label: Text('All (${conversations.length})'),
                                  selected: !_unreadOnly,
                                  onSelected: (_) =>
                                      setState(() => _unreadOnly = false),
                                ),
                                ChoiceChip(
                                  label: Text(
                                    'Unread (${conversations.where((item) => provider.unreadCountForConversation(item.id) > 0).length})',
                                  ),
                                  selected: _unreadOnly,
                                  onSelected: (_) =>
                                      setState(() => _unreadOnly = true),
                                ),
                              ],
                            )
                          else
                            Text(
                              '${provider.totalUnreadCount} unread '
                              '${provider.totalUnreadCount == 1 ? 'message' : 'messages'}',
                              style: TextStyle(
                                color: context.fishColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }

                    if (visibleConversations.isEmpty) {
                      if (conversations.isEmpty) {
                        return WorkspaceEmptyState(
                          icon: Icons.mark_chat_unread_outlined,
                          title: 'No conversations yet',
                          message: user.isFisherman
                              ? 'Open a buyer request and choose Message Buyer to discuss price, availability and pickup.'
                              : 'Choose Message Fisherman on a catch listing to ask about availability and pickup.',
                          action: user.isFisherman
                              ? 'Find buyers'
                              : 'Browse catches',
                          onPressed: () => AccountShell.selectTab(
                            context,
                            user.isFisherman ? 2 : 0,
                          ),
                        );
                      }
                      if (unreadOnly) {
                        return TextButton(
                          onPressed: () => setState(() => _unreadOnly = false),
                          child: const Text(
                            'No unread matches. Show all conversations',
                          ),
                        );
                      }
                      return _emptyState(
                        hasConversations: conversations.isNotEmpty,
                      );
                    }

                    final conversation = visibleConversations[index - 1];
                    final otherId = conversation.otherParticipantId(user.id);

                    final participant = otherId == null
                        ? null
                        : auth.userById(otherId);

                    return _conversationCard(
                      conversation: conversation,
                      split: split,
                      participant: participant,
                      lastMessage: provider.lastMessageFor(conversation.id),
                      accountId: user.id,
                      unreadCount: provider.unreadCountForConversation(
                        conversation.id,
                      ),
                    );
                  },
                );
                if (!split && _selected == null) return inbox;
                final selected = _selected;
                final chat = selected == null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.forum_outlined,
                              size: 42,
                              color: context.fishColors.primary,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Choose a conversation',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ChatScreen(
                        key: _chatKey,
                        conversationId: selected,
                        embedded: true,
                      );
                if (!split) {
                  return Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => setState(() => _selected = null),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Inbox'),
                        ),
                      ),
                      Expanded(child: chat),
                    ],
                  );
                }
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: banner,
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          SizedBox(width: 368, child: inbox),
                          VerticalDivider(
                            width: 1,
                            color: context.fishColors.border,
                          ),
                          Expanded(child: chat),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
