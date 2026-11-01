import 'package:flutter/material.dart';

import '../../models/buyer_request.dart';
import 'buyer_request_details_screen.dart';
import 'buyer_requests_screen.dart';

/// Connects the buyer-request feed to the selected post.
class BuyersHomeScreen extends StatelessWidget {
  const BuyersHomeScreen({
    super.key,
    this.onMessageBuyer,
    this.onEditRequest,
    this.commentsBuilder,
  });

  final ValueChanged<BuyerRequest>? onMessageBuyer;
  final ValueChanged<BuyerRequest>? onEditRequest;

  final Widget Function(
    BuildContext context,
    BuyerRequest request,
  )? commentsBuilder;

  void _openRequest(
    BuildContext context,
    BuyerRequest request,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BuyerRequestDetailsScreen(
          requestId: request.id,
          onMessageBuyer: onMessageBuyer,
          onEditRequest: onEditRequest,
          commentsBuilder: commentsBuilder,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BuyerRequestsScreen(
      onRequestSelected: (request) {
        FocusScope.of(context).unfocus();
        _openRequest(context, request);
      },
    );
  }
}