import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/buyer_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buyer_requests_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class BuyerRequestDetailsScreen extends StatelessWidget {
  const BuyerRequestDetailsScreen({
    super.key,
    required this.requestId,
    this.onMessageBuyer,
    this.onEditRequest,
    this.commentsBuilder,
  });

  final String requestId;

  final ValueChanged<BuyerRequest>? onMessageBuyer;
  final ValueChanged<BuyerRequest>? onEditRequest;

  /// The comments section will be supplied when its provider is ready.
  final Widget Function(
    BuildContext context,
    BuyerRequest request,
  )? commentsBuilder;

  String _number(double value) {
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '${local.day}/${local.month}/${local.year}'
        ' · $hour:$minute $period';
  }

  Widget _section({
    required String title,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Future<void> _confirmStatusChange(
    BuildContext context,
    BuyerRequest request,
  ) async {
    final auth = context.read<AuthProvider>();
    final owner = auth.currentUser;

    if (owner == null ||
        !owner.isBuyer ||
        owner.id != request.buyerId) {
      return;
    }

    final nextStatus = request.isOpen
        ? BuyerRequestStatus.closed
        : BuyerRequestStatus.open;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            request.isOpen ? 'Close this request?' : 'Reopen this request?',
          ),
          content: Text(
            request.isOpen
                ? 'Fishermen will see that you are no longer '
                    'looking for fish through this post.'
                : 'Fishermen will see that you are looking '
                    'for fish through this post again.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(
                request.isOpen ? 'Close Request' : 'Reopen Request',
              ),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final currentUser = context.read<AuthProvider>().currentUser;

    if (currentUser == null || currentUser.id != owner.id) {
      return;
    }

    final error = context.read<BuyerRequestsProvider>().setStatus(
          owner: currentUser,
          requestId: request.id,
          status: nextStatus,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (nextStatus == BuyerRequestStatus.closed
                  ? 'Request closed'
                  : 'Request reopened'),
        ),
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

    final request = context
        .watch<BuyerRequestsProvider>()
        .requestById(requestId);

    final appBar = FishConAppBar(
      title: 'Buyer Request',
      showBackButton: true,
      onSettingsPressed: () {
        AccountShell.openSettings(context);
      },
      onNotificationsPressed: () {
        AccountShell.openNotifications(context);
      },
    );

    if (request == null) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This buyer request is no longer available.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final buyer = auth.userById(request.buyerId);
    final isOwner = user.id == request.buyerId && user.isBuyer;

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                AppColors.selectedBackground,
                            foregroundColor: AppColors.primary,
                            child: Text(buyer?.initials ?? '?'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  buyer?.fullName ??
                                      'Profile unavailable',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (buyer != null &&
                                    buyer.businessName.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    buyer.businessName,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  'Posted ${_dateTime(request.postedAt)}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (isOwner) ...[
                        const Text(
                          'Your request',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        'Looking for ${request.fishName}',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${_number(request.quantityNeededKg)} kg needed',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request.budgetPerKg == null
                            ? 'Budget not specified'
                            : 'Budget: '
                                '₱${_number(request.budgetPerKg!)}/kg',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        request.status.label,
                        style: TextStyle(
                          color: request.isOpen
                              ? AppColors.success
                              : AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _section(
                        title: 'Location',
                        child: Text(
                          request.locationLabel,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      _section(
                        title: 'Request Details',
                        child: Text(
                          request.description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      if (!request.isOpen) ...[
                        const SizedBox(height: 20),
                        const Text(
                          'This request is closed. The buyer is no '
                          'longer seeking fish through this post.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                      if (isOwner) ...[
                        const SizedBox(height: 24),
                        if (onEditRequest != null) ...[
                          ElevatedButton(
                            onPressed: () => onEditRequest!(request),
                            child: const Text('Edit Request'),
                          ),
                          const SizedBox(height: 12),
                        ],
                        OutlinedButton(
                          onPressed: () {
                            _confirmStatusChange(context, request);
                          },
                          child: Text(
                            request.isOpen
                                ? 'Close Request'
                                : 'Reopen Request',
                          ),
                        ),
                      ] else if (onMessageBuyer != null) ...[
                        const SizedBox(height: 24),
                        OutlinedButton(
                          onPressed: buyer == null
                              ? null
                              : () => onMessageBuyer!(request),
                          child: const Text('Message Buyer'),
                        ),
                      ],
                    ],
                  ),
                ),
                if (commentsBuilder != null) ...[
                  const SizedBox(height: 24),
                  commentsBuilder!(context, request),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}