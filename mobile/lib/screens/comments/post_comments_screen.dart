import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../../models/post_comment.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buyer_requests_provider.dart';
import '../../providers/catches_provider.dart';
import '../../widgets/fishcon_app_bar.dart';
import '../../widgets/post_comments_section.dart';
import '../marketplace/catch_details_screen.dart';

/// Displays the public conversation for a catch or buyer request.
class PostCommentsScreen extends StatelessWidget {
  const PostCommentsScreen({
    super.key,
    required this.postType,
    required this.postId,
    this.onCatchSelected,
  });

  final CommentPostType postType;
  final String postId;

  /// Allows the parent to provide its complete catch-details navigation.
  final ValueChanged<CatchListing>? onCatchSelected;

  void _openAttachedCatch(
    BuildContext context,
    CatchListing listing,
  ) {
    if (onCatchSelected != null) {
      onCatchSelected!(listing);
      return;
    }

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (detailsContext) {
          return CatchDetailsScreen(
            listingId: listing.id,
            resolveFisherman: (fishermanId) {
              return detailsContext
                  .read<AuthProvider>()
                  .userById(fishermanId);
            },
            onViewQuestions: (selectedListing) {
              Navigator.of(detailsContext).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => PostCommentsScreen(
                    postType: CommentPostType.catchListing,
                    postId: selectedListing.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final String? postTitle;
    final String description;

    switch (postType) {
      case CommentPostType.catchListing:
        final listing = context
            .watch<CatchesProvider>()
            .listingById(postId);

        postTitle = listing?.fishName;
        description = 'Public questions about this catch.';
        break;

      case CommentPostType.buyerRequest:
        final request = context
            .watch<BuyerRequestsProvider>()
            .requestById(postId);

        postTitle = request == null
            ? null
            : 'Looking for ${request.fishName}';
        description = 'Public responses to this buyer request.';
        break;
    }

    return Scaffold(
      appBar: FishConAppBar(
        title: postType == CommentPostType.catchListing
            ? 'Questions and Replies'
            : 'Comments and Replies',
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
            child: postTitle == null
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'This post is no longer available.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        postTitle,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      PostCommentsSection(
                        key: ValueKey('${postType.name}:$postId'),
                        postType: postType,
                        postId: postId,
                        onCatchSelected: (listing) {
                          _openAttachedCatch(context, listing);
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}