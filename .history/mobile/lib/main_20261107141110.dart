import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/account_shell.dart';
import 'app/auth_gate.dart';
import 'models/app_notification.dart';
import 'models/catch_listing.dart';
import 'models/catch_order.dart';
import 'models/post_comment.dart';
import 'providers/auth_provider.dart';
import 'providers/buyer_requests_provider.dart';
import 'providers/catches_provider.dart';
import 'providers/comments_provider.dart';
import 'providers/messages_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/buyers/buyer_request_details_screen.dart';
import 'screens/buyers/buyer_request_form_screen.dart';
import 'screens/buyers/buyers_home_screen.dart';
import 'screens/comments/post_comments_screen.dart';
import 'screens/home/buyer_navigation_screen.dart';
import 'screens/home/main_navigation_screen.dart';
import 'screens/marketplace/catch_details_screen.dart';
import 'screens/messages/chat_screen.dart';
import 'screens/messages/conversations_screen.dart';
import 'screens/orders/order_details_screen.dart';
import 'screens/orders/order_summary_screen.dart';
import 'screens/orders/orders_screen.dart';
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
          create: (context) => CatchesProvider(
            authProvider: context.read<AuthProvider>(),
            notificationsProvider:
                context.read<NotificationsProvider>(),
          ),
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
        ChangeNotifierProvider(
          create: (context) => OrdersProvider(
            catchesProvider: context.read<CatchesProvider>(),
            notificationsProvider:
                context.read<NotificationsProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MessagesProvider(
            authProvider: context.read<AuthProvider>(),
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

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openConversations(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const ConversationsScreen(),
      ),
    );
  }

  void _startChat(
    BuildContext context, {
    required String recipientId,
  }) {
    try {
      final conversation =
          context.read<MessagesProvider>().startConversation(
                recipientId: recipientId,
              );

      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(
            conversationId: conversation.id,
          ),
        ),
      );
    } on StateError catch (error) {
      _showFeedback(context, error.message.toString());
    } on ArgumentError catch (error) {
      _showFeedback(context, error.message.toString());
    }
  }

  void _messageOrderParticipant(
    BuildContext context,
    CatchOrder order,
  ) {
    final user = context.read<AuthProvider>().currentUser;

    if (user == null) {
      return;
    }

    final String recipientId;

    if (user.id == order.buyerId) {
      recipientId = order.fishermanId;
    } else if (user.id == order.fishermanId) {
      recipientId = order.buyerId;
    } else {
      _showFeedback(
        context,
        'This order is unavailable for your account.',
      );
      return;
    }

    _startChat(
      context,
      recipientId: recipientId,
    );
  }

  void _showNotificationSummary(
    BuildContext context,
    AppNotification notification,
  ) {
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

  WidgetBuilder? _notificationDestination(
    AppNotification notification,
  ) {
    switch (notification.destination) {
      case NotificationDestination.order:
        return (context) => OrderDetailsScreen(
              orderId: notification.targetId,
              onMessageParticipant: (order) {
                _messageOrderParticipant(context, order);
              },
            );

      case NotificationDestination.catchListing:
        if (notification.relatedCommentId != null) {
          return (context) => _buildCatchQuestions(
                context,
                notification.targetId,
              );
        }

        return (context) => _buildCatchDetails(
              context,
              notification.targetId,
            );

      case NotificationDestination.buyerRequest:
        return (context) => _buildBuyerRequestDetails(
              context,
              notification.targetId,
            );

      case NotificationDestination.conversation:
        return (_) => ChatScreen(
              conversationId: notification.targetId,
            );
    }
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

  void _openOrderSummary(
    BuildContext context,
    CatchListing listing,
  ) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => OrderSummaryScreen(
          listingId: listing.id,
        ),
      ),
    );
  }

  void _openOrders(
    BuildContext context, {
    String? listingId,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (ordersContext) => OrdersScreen(
          listingId: listingId,
          onMessageParticipant: (order) {
            _messageOrderParticipant(ordersContext, order);
          },
        ),
      ),
    );
  }

  Widget _buildCatchQuestions(
    BuildContext context,
    String listingId,
  ) {
    return PostCommentsScreen(
      postType: CommentPostType.catchListing,
      postId: listingId,
      onCatchSelected: (attachedListing) {
        _openCatch(context, attachedListing);
      },
    );
  }

  void _openCatchQuestions(
    BuildContext context,
    CatchListing listing,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (commentsContext) {
          return _buildCatchQuestions(
            commentsContext,
            listing.id,
          );
        },
      ),
    );
  }

  Widget _buildCatchDetails(
    BuildContext context,
    String listingId,
  ) {
    return CatchDetailsScreen(
      listingId: listingId,
      resolveFisherman: (fishermanId) {
        return context.read<AuthProvider>().userById(fishermanId);
      },
      onOrder: (listing) {
        _openOrderSummary(context, listing);
      },
      onMessage: (listing) {
        _startChat(
          context,
          recipientId: listing.fishermanId,
        );
      },
      onEdit: (listing) {
        _openCatchForm(
          context,
          listingId: listing.id,
        );
      },
      onManageOrders: (listing) {
        _openOrders(
          context,
          listingId: listing.id,
        );
      },
      onViewQuestions: (listing) {
        _openCatchQuestions(context, listing);
      },
    );
  }

  void _openCatch(
    BuildContext context,
    CatchListing listing,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (detailsContext) {
          return _buildCatchDetails(
            detailsContext,
            listing.id,
          );
        },
      ),
    );
  }

  Widget _buildBuyerRequestDetails(
    BuildContext context,
    String requestId,
  ) {
    return BuyerRequestDetailsScreen(
      requestId: requestId,
      onMessageBuyer: (request) {
        _startChat(
          context,
          recipientId: request.buyerId,
        );
      },
      onEditRequest: (request) {
        Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => BuyerRequestFormScreen(
              requestId: request.id,
            ),
          ),
        );
      },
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
  }

  Widget _buildFishermanShell(BuildContext context) {
    return AccountShell(
      notificationDestinationBuilder: _notificationDestination,
      onNotificationSelected: (notification) {
        _showNotificationSummary(context, notification);
      },
      homeBuilder: (homeContext) {
        return MainNavigationScreen(
          onMessagesPressed: () {
            _openConversations(homeContext);
          },
          recordsBuilder: (recordsContext) {
            return RecordsHomeScreen(
              onOrderRequestsPressed: () {
                _openOrders(recordsContext);
              },
              onManageOrders: (listing) {
                _openOrders(
                  recordsContext,
                  listingId: listing.id,
                );
              },
              onViewQuestions: (listing) {
                _openCatchQuestions(recordsContext, listing);
              },
            );
          },
          buyersBuilder: (buyersContext) {
            return BuyersHomeScreen(
              onMessageBuyer: (request) {
                _startChat(
                  buyersContext,
                  recipientId: request.buyerId,
                );
              },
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
          onMessage: (listing) {
            _startChat(
              homeContext,
              recipientId: listing.fishermanId,
            );
          },
          onEdit: (listing) {
            _openCatchForm(
              homeContext,
              listingId: listing.id,
            );
          },
          onManageOrders: (listing) {
            _openOrders(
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
    return AccountShell(
      notificationDestinationBuilder: _notificationDestination,
      onNotificationSelected: (notification) {
        _showNotificationSummary(context, notification);
      },
      homeBuilder: (homeContext) {
        return BuyerNavigationScreen(
          onMessagesPressed: () {
            _openConversations(homeContext);
          },
          onMessageFisherman: (listing) {
            _startChat(
              homeContext,
              recipientId: listing.fishermanId,
            );
          },
          onMessageParticipant: (order) {
            _messageOrderParticipant(homeContext, order);
          },
          onViewQuestions: (listing) {
            _openCatchQuestions(homeContext, listing);
          },
        );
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
}