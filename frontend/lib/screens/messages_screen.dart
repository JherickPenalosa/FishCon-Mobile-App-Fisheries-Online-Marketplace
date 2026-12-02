import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/conversation.dart';
import '../providers/auth_provider.dart';
import '../providers/messages_provider.dart';
import '../widgets/messages/conversation_card.dart';

/// Inbox for the current account. Opening a conversation is handled by
/// the application root; messages are marked read by the visible chat.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({
    super.key,
    required this.authProvider,
    required this.messagesProvider,
    required this.onConversationSelected,
  });

  final AuthProvider authProvider;
  final MessagesProvider messagesProvider;

  /// Receives the other participant's account ID, not the conversation ID.
  final ValueChanged<String> onConversationSelected;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _searchController = TextEditingController();
  bool _unreadOnly = false;

  static String _normalize(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  bool get _hasFilters =>
      _unreadOnly || _normalize(_searchController.text).isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _unreadOnly = false;
    });
  }

  List<Conversation> _filter(List<Conversation> conversations) {
    final query = _normalize(_searchController.text);

    return conversations.where((conversation) {
      if (_unreadOnly && !conversation.hasUnreadMessages) return false;
      if (query.isEmpty) return true;

      return _normalize(
        [
          conversation.participantName,
          conversation.participantRoleLabel,
          conversation.previewText,
        ].join(' '),
      ).contains(query);
    }).toList();
  }

  Widget _summary(List<Conversation> conversations) {
    final unreadMessages = conversations.fold<int>(
      0,
      (total, conversation) => total + conversation.unreadCount,
    );
    final unreadConversations = conversations
        .where((conversation) => conversation.hasUnreadMessages)
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        children: [
          _metric('Conversations', conversations.length),
          _metric('Unread conversations', unreadConversations),
          _metric('Unread messages', unreadMessages),
        ],
      ),
    );
  }

  Widget _metric(String label, int value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _filters(List<Conversation> conversations) {
    final unreadCount = conversations
        .where((conversation) => conversation.hasUnreadMessages)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Search conversations',
            hintText: 'Name, role or latest message',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      setState(() => _searchController.clear());
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: Text('All (${conversations.length})'),
              selected: !_unreadOnly,
              onSelected: (_) => setState(() => _unreadOnly = false),
            ),
            ChoiceChip(
              label: Text('Unread ($unreadCount)'),
              selected: _unreadOnly,
              onSelected: (_) => setState(() => _unreadOnly = true),
            ),
            if (_hasFilters)
              TextButton(
                onPressed: _resetFilters,
                child: const Text('Reset filters'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _emptyState({
    required bool hasConversations,
    required bool isFisherman,
  }) {
    final title = !hasConversations
        ? 'No conversations yet'
        : _unreadOnly && _normalize(_searchController.text).isEmpty
        ? 'No unread conversations'
        : 'No matching conversations';
    final description = !hasConversations
        ? isFisherman
              ? 'Messages from buyers will appear here when a conversation starts.'
              : 'Open a catch in Marketplace and message its fisherman to start a conversation.'
        : 'Try changing your search or resetting the filters.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.chat_bubble_outline,
            size: 42,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          if (_hasFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _resetFilters,
              child: const Text('Reset filters'),
            ),
          ],
        ],
      ),
    );
  }

  void _openConversation(Conversation conversation) {
    final currentUser = widget.authProvider.currentUser;
    if (currentUser == null ||
        currentUser.id != conversation.currentUserId ||
        !widget.messagesProvider.canMessage(conversation.participantId)) {
      return;
    }

    // Do not mark messages read here. The chat screen does so when visible.
    widget.onConversationSelected(conversation.participantId);
  }

  @override
  Widget build(BuildContext context) {
    // MessagesProvider forwards authentication changes as well.
    return ListenableBuilder(
      listenable: widget.messagesProvider,
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        if (user == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Log in to view your messages.'),
            ),
          );
        }

        final conversations = widget.messagesProvider.conversations;
        final results = _filter(conversations);

        return LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 20.0 : 32.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        padding,
                        padding,
                        padding,
                        20,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Your conversations',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              user.isFisherman
                                  ? 'Keep in touch with buyers about catches, reservations and pickup arrangements.'
                                  : 'Message fishermen about available catches, reservations and pickup arrangements.',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _summary(conversations),
                            const SizedBox(height: 24),
                            _filters(conversations),
                            const SizedBox(height: 20),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                'Showing ${results.length} of '
                                '${conversations.length} conversations · Newest first',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        padding,
                        0,
                        padding,
                        padding,
                      ),
                      sliver: results.isEmpty
                          ? SliverToBoxAdapter(
                              child: _emptyState(
                                hasConversations: conversations.isNotEmpty,
                                isFisherman: user.isFisherman,
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final conversation = results[index];
                                return Padding(
                                  key: ValueKey(conversation.id),
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: ConversationCard(
                                    conversation: conversation,
                                    onTap: () =>
                                        _openConversation(conversation),
                                  ),
                                );
                              }, childCount: results.length),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
