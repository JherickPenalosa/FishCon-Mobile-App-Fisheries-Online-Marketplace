import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/buyer_request.dart';
import '../models/catch_listing.dart';
import '../models/catch_order.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import '../models/post_comment.dart';
import 'repository.dart';
import 'settings_repository.dart';

/// One set of repositories per running app, shared across account switches.
class MarketplaceRepositories<U extends AppUser> {
  const MarketplaceRepositories({
    required this.accounts,
    required this.listings,
    required this.requests,
    required this.orders,
    required this.conversations,
    required this.messages,
    required this.comments,
    required this.notifications,
    required this.settings,
  });

  final Repository<U> accounts;
  final Repository<CatchListing> listings;
  final Repository<BuyerRequest> requests;
  final Repository<CatchOrder> orders;
  final Repository<ChatConversation> conversations;
  final Repository<ChatMessage> messages;
  final Repository<PostComment> comments;
  final Repository<AppNotification> notifications;
  final SettingsRepository settings;
}
