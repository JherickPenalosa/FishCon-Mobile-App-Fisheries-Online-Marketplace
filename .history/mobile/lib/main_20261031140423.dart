import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/account_shell.dart';
import 'app/auth_gate.dart';
import 'models/app_notification.dart';
import 'models/catch_listing.dart';
import 'models/post_comment.dart';
import 'providers/auth_provider.dart';
import 'providers/buyer_requests_provider.dart';
import 'providers/catches_provider.dart';
import 'providers/comments_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/buyers/buyers_home_screen.dart';
import 'screens/comments/post_comments_screen.dart';
import 'screens/home/main_navigation_screen.dart';
import 'screens/home/session_home_screen.dart';
import 'screens/marketplace/catch_details_screen.dart';
import 'screens/records/catch_form_screen.dart';
import 'screens/records/records_home_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/post_comments_section.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationsProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => CatchesProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => BuyerRequestsProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => CommentsProvider(
            catchesProvider: context.read<CatchesProvider>(),
            buyerRequestsProvider:
                context.read<BuyerRequestsProvider>(),
            notificationsProvider:
                context.read<NotificationsProvider>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  void _showNotificationSummary(
    BuildContext context,
    AppNotification notification,
  ) {
    // Related-content navigation will replace this summary later.
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(notification.title),
          content: SingleChildScrollView(
            child: Text(notification.message),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _openCatchForm(
    BuildContext context, {
    String? listingId,
  }) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CatchFormScreen(
          listingId: listingId,
        ),
      ),
    );
  }

  void _openCatchQuestions(
    BuildContext context,
    CatchListing listing,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (commentsContext) {
          return PostCommentsScreen(
            postType: CommentPostType.catchListing,
            postId: listing.id,
            onCatchSelected: (attachedListing) {
              _openCatch(commentsContext, attachedListing);
            },
          );
        },
      ),
    );
  }

  void _openCatch(
    BuildContext context,
    CatchListing listing,
  ) {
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
            onEdit: (selectedListing) {
              _openCatchForm(
                detailsContext,
                listingId: selectedListing.id,
              );
            },
            onViewQuestions: (selectedListing) {
              _openCatchQuestions(
                detailsContext,
                selectedListing,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFishermanShell(BuildContext context) {
    return AccountShell(
      onNotificationSelected: (notification) {
        _showNotificationSummary(context, notification);
      },
      homeBuilder: (homeContext) {
        return MainNavigationScreen(
          recordsBuilder: (recordsContext) {
            return RecordsHomeScreen(
              onViewQuestions: (listing) {
                _openCatchQuestions(recordsContext, listing);
              },
            );
          },
          buyersBuilder: (_) {
            return BuyersHomeScreen(
              commentsBuilder: (postContext, request) {
                return PostCommentsSection(
                  key: ValueKey('buyer_request_${request.id}'),
                  postType: CommentPostType.buyerRequest,
                  postId: request.id,
                  onCatchSelected: (listing) {
                    _openCatch(postContext, listing);
                  },
                );
              },
            );
          },
          onEdit: (listing) {
            _openCatchForm(
              homeContext,
              listingId: listing.id,
            );
          },
          onViewQuestions: (listing) {
            _openCatchQuestions(homeContext, listing);
          },
        );
      },
    );
  }

  Widget _buildBuyerShell(BuildContext context) {
    // The buyer's dedicated navigation will be built separately.
    return AccountShell(
      homeBuilder: (_) => const SessionHomeScreen(),
      onNotificationSelected: (notification) {
        _showNotificationSummary(context, notification);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FishCon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: AuthGate(
        fishermanBuilder: _buildFishermanShell,
        buyerBuilder: _buildBuyerShell,
      ),
    );
  }
}f