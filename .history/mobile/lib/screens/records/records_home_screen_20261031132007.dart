import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../marketplace/catch_details_screen.dart';
import 'catch_form_screen.dart';
import 'my_records_screen.dart';

/// Connects My Records to catch publishing, details, and editing.
class RecordsHomeScreen extends StatelessWidget {
  const RecordsHomeScreen({
    super.key,
    this.onOrderRequestsPressed,
    this.onManageOrders,
    this.onViewQuestions,
  });

  final VoidCallback? onOrderRequestsPressed;
  final ValueChanged<CatchListing>? onManageOrders;
  final ValueChanged<CatchListing>? onViewQuestions;

  void _openForm(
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
              _openForm(
                detailsContext,
                listingId: selectedListing.id,
              );
            },
            onManageOrders: onManageOrders,
            onViewQuestions: onViewQuestions,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MyRecordsScreen(
      onAddCatch: () {
        _openForm(context);
      },
      onCatchSelected: (listing) {
        _openCatch(context, listing);
      },
      onOrderRequestsPressed: onOrderRequestsPressed,
    );
  }
}