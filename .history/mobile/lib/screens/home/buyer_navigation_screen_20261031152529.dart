import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_navigation_controller.dart';
import '../../models/catch_listing.dart';
import '../../models/catch_order.dart';
import '../../providers/auth_provider.dart';
import '../buyers/my_buyer_requests_screen.dart';
import '../marketplace/catch_details_screen.dart';
import '../orders/order_summary_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/profile_screen.dart';
import 'marketplace_home_screen.dart';

/// Buyer's main sections.
///
/// AccountShell owns the bottom navigation and selected tab.
class BuyerNavigationScreen extends StatefulWidget {
  const BuyerNavigationScreen({
    super.key,
    this.onMessagesPressed,
    this.onMessageFisherman,
    this.onMessageParticipant,
    this.onViewQuestions,
  });

  final VoidCallback? onMessagesPressed;
  final ValueChanged<CatchListing>? onMessageFisherman;
  final ValueChanged<CatchOrder>? onMessageParticipant;
  final ValueChanged<CatchListing>? onViewQuestions;

  @override
  State<BuyerNavigationScreen> createState() =>
      _BuyerNavigationScreenState();
}

class _BuyerNavigationScreenState extends State<BuyerNavigationScreen> {
  void _openOrderSummary(CatchListing listing) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => OrderSummaryScreen(
          listingId: listing.id,
        ),
      ),
    );
  }

  void _openEditProfile() {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const EditProfileScreen(),
      ),
    );
  }

  void _openAttachedCatch(CatchListing listing) {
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
            onOrder: _openOrderSummary,
            onMessage: widget.onMessageFisherman,
            onViewQuestions: widget.onViewQuestions,
          );
        },
      ),
    );
  }

  void _openMyBuyerRequests() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MyBuyerRequestsScreen(
          onCatchSelected: _openAttachedCatch,
        ),
      ),
    );
  }

  Widget _section(
    int index,
    AccountNavigationController navigation,
  ) {
    if (!navigation.hasVisited(index)) {
      return const SizedBox.shrink();
    }

    switch (index) {
      case 0:
        return MarketplaceHomeScreen(
          onMessagesPressed: widget.onMessagesPressed,
          onOrder: _openOrderSummary,
          onMessage: widget.onMessageFisherman,
          onViewQuestions: widget.onViewQuestions,
        );

      case 1:
        return OrdersScreen(
          showBackButton: false,
          onMessageParticipant: widget.onMessageParticipant,
        );

      case 2:
        return ProfileScreen(
          onEditProfile: _openEditProfile,
          onBuyerRequestsPressed: _openMyBuyerRequests,
        );

      default:
        throw StateError('Unknown buyer navigation section: $index');
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigation =
        context.watch<AccountNavigationController>();

    return IndexedStack(
      index: navigation.selectedIndex,
      children: [
        for (int index = 0; index < 3; index++)
          TickerMode(
            enabled: index == navigation.selectedIndex,
            child: ExcludeFocus(
              excluding: index != navigation.selectedIndex,
              child: _section(index, navigation),
            ),
          ),
      ],
    );
  }
}