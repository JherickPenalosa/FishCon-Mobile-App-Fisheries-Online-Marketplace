import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../marketplace/catch_details_screen.dart';
import '../marketplace/marketplace_screen.dart';

/// Connects marketplace cards to their catch details.
///
/// AccountShell provides the surrounding authenticated navigation.
class MarketplaceHomeScreen extends StatelessWidget {
  const MarketplaceHomeScreen({
    super.key,
    this.onMessagesPressed,
    this.onOrder,
    this.onMessage,
    this.onEdit,
    this.onManageOrders,
    this.onViewQuestions,
  });

  final VoidCallback? onMessagesPressed;

  final ValueChanged<CatchListing>? onOrder;
  final ValueChanged<CatchListing>? onMessage;
  final ValueChanged<CatchListing>? onEdit;
  final ValueChanged<CatchListing>? onManageOrders;
  final ValueChanged<CatchListing>? onViewQuestions;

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
            onOrder: onOrder,
            onMessage: onMessage,
            onEdit: onEdit,
            onManageOrders: onManageOrders,
            onViewQuestions: onViewQuestions,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MarketplaceScreen(
      onCatchSelected: (listing) {
        _openCatch(context, listing);
      },
      onMessagesPressed: onMessagesPressed,
    );
  }
}