import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/fishcon_app_bar.dart';
import '../../widgets/harbor_banner.dart';

enum _OrderAction { accept, decline, cancel, complete }

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    this.onMessageParticipant,
  });

  final String orderId;
  final ValueChanged<CatchOrder>? onMessageParticipant;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _busy = false;

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    final time = TimeOfDay.fromDateTime(local).format(context);

    return '${local.day}/${local.month}/${local.year} · $time';
  }

  Color _statusColor(OrderStatus status) {
    return switch (status) {
      OrderStatus.pending => context.fishColors.warning,
      OrderStatus.confirmed => context.fishColors.primary,
      OrderStatus.completed => context.fishColors.success,
      OrderStatus.declined => context.fishColors.error,
      OrderStatus.cancelled => context.fishColors.textMuted,
    };
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.fishColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }

  Widget _section({required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.fishColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            decoration: BoxDecoration(
              color: context.fishColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.fishColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performAction(CatchOrder order, _OrderAction action) async {
    if (_busy) {
      return;
    }

    final accountId = context.read<AuthProvider>().currentUser?.id;

    if (accountId == null) {
      return;
    }

    final (title, message, buttonLabel) = switch (action) {
      _OrderAction.accept => (
        'Accept this order?',
        'Reserve ${_number(order.quantityKg)} kg of '
            '${order.fishName} for this buyer at '
            '₱${order.pricePerKg.toStringAsFixed(2)}/kg.',
        'Accept Order',
      ),
      _OrderAction.decline => (
        'Decline this request?',
        'The buyer will be notified. No stock has been '
            'reserved for this pending request.',
        'Decline Request',
      ),
      _OrderAction.cancel => (
        'Cancel this order?',
        order.isConfirmed
            ? 'The reserved quantity will be released and '
                  'the other participant will be notified.'
            : 'The fisherman will be notified that you '
                  'cancelled your pending request.',
        'Cancel Order',
      ),
      _OrderAction.complete => (
        'Mark this order completed?',
        'Confirm that pickup and payment have both been '
            'completed. The reserved quantity will be recorded as sold.',
        'Mark Completed',
      ),
    };

    setState(() {
      _busy = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('Go Back'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(buttonLabel),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) {
        return;
      }

      final actor = context.read<AuthProvider>().currentUser;

      if (actor == null || actor.id != accountId) {
        return;
      }

      final provider = context.read<OrdersProvider>();

      // The provider rechecks ownership, status, and stock.
      final error = switch (action) {
        _OrderAction.accept => provider.acceptOrder(
          fisherman: actor,
          orderId: order.id,
        ),
        _OrderAction.decline => provider.declineOrder(
          fisherman: actor,
          orderId: order.id,
        ),
        _OrderAction.cancel => provider.cancelOrder(
          actor: actor,
          orderId: order.id,
        ),
        _OrderAction.complete => provider.completeOrder(
          fisherman: actor,
          orderId: order.id,
        ),
      };

      final successMessage = switch (action) {
        _OrderAction.accept => 'Order confirmed',
        _OrderAction.decline => 'Order declined',
        _OrderAction.cancel => 'Order cancelled',
        _OrderAction.complete => 'Order marked completed',
      };

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error ?? successMessage)));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Widget _actions({
    required CatchOrder order,
    required bool isFisherman,
    required bool isBuyer,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isFisherman && order.isPending) ...[
          ElevatedButton(
            onPressed: _busy
                ? null
                : () => _performAction(order, _OrderAction.accept),
            child: const Text('Accept Order'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => _performAction(order, _OrderAction.decline),
            child: const Text('Decline Request'),
          ),
          const SizedBox(height: 12),
        ],
        if (isFisherman && order.isConfirmed) ...[
          ElevatedButton(
            onPressed: _busy
                ? null
                : () => _performAction(order, _OrderAction.complete),
            child: const Text('Mark Completed'),
          ),
          const SizedBox(height: 12),
        ],
        if ((isBuyer && order.canBuyerCancel) ||
            (isFisherman && order.isConfirmed)) ...[
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => _performAction(order, _OrderAction.cancel),
            child: const Text('Cancel Order'),
          ),
          const SizedBox(height: 12),
        ],
        if (widget.onMessageParticipant != null)
          OutlinedButton(
            onPressed: _busy ? null : () => widget.onMessageParticipant!(order),
            child: Text(isFisherman ? 'Message Buyer' : 'Message Fisherman'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final order = context.watch<OrdersProvider>().orderById(widget.orderId);

    final isFisherman =
        order != null && user.isFisherman && order.fishermanId == user.id;

    final isBuyer = order != null && user.isBuyer && order.buyerId == user.id;

    final appBar = FishConAppBar(
      title: 'Order Details',
      showBackButton: true,
      onBackPressed: () {
        if (!_busy) {
          Navigator.of(context).maybePop();
        }
      },
      onSettingsPressed: () {
        if (!_busy) {
          AccountShell.openSettings(context);
        }
      },
      onNotificationsPressed: () {
        if (!_busy) {
          AccountShell.openNotifications(context);
        }
      },
    );

    if (order == null || (!isFisherman && !isBuyer)) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This order is unavailable for your account.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final buyer = auth.userById(order.buyerId);
    final fisherman = auth.userById(order.fishermanId);
    final cancelledBy = order.cancelledById == null
        ? null
        : auth.userById(order.cancelledById!);

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: appBar,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: WorkspaceColumns.desktop(context) ? 1080 : 600,
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  HarborBanner(
                    heading: order.fishName,
                    description:
                        '${_number(order.quantityKg)} kg · ₱${order.totalAmount.toStringAsFixed(2)}',
                    symbol: Icons.receipt_long_outlined,
                    actions: const [],
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(order.status)
                              .withValues(alpha: .13),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          order.status.label,
                          style: TextStyle(
                            color: _statusColor(order.status),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        'Order reference: ${order.id}',
                        style: TextStyle(
                          color: context.fishColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  WorkspaceColumns(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _section(
                            title: 'Order Summary',
                            children: [
                              _detail(
                                'Quantity',
                                '${_number(order.quantityKg)} kg',
                              ),
                              _detail(
                                'Price per kilogram',
                                '₱${order.pricePerKg.toStringAsFixed(2)}',
                              ),
                              _detail(
                                'Total amount',
                                '₱${order.totalAmount.toStringAsFixed(2)}',
                              ),
                              _detail(
                                'Buyer note',
                                order.buyerNote.isEmpty
                                    ? 'No note provided'
                                    : order.buyerNote,
                              ),
                            ],
                          ),
                          _section(
                            title: 'Pickup and Payment',
                            children: [
                              _detail(
                                'Pickup / landing location',
                                '${order.pickupLocation}\n'
                                    '${order.locationLabel}',
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: 16),
                                child: Text(
                                  'Arrange pickup and payment directly '
                                  'with the other participant.',
                                  style: TextStyle(
                                    color: context.fishColors.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _section(
                            title: 'Participants',
                            children: [
                              _detail(
                                'Buyer',
                                buyer?.fullName ?? 'Profile unavailable',
                              ),
                              if (buyer != null)
                                _detail(
                                  'Buyer contact number',
                                  buyer.contactNumber,
                                ),
                              _detail(
                                'Fisherman',
                                fisherman?.fullName ?? 'Profile unavailable',
                              ),
                              if (fisherman != null)
                                _detail(
                                  'Fisherman contact number',
                                  fisherman.contactNumber,
                                ),
                            ],
                          ),
                          _section(
                            title: 'Order History',
                            children: [
                              _detail(
                                'Request submitted',
                                _dateTime(order.createdAt),
                              ),
                              if (order.confirmedAt != null)
                                _detail(
                                  'Confirmed',
                                  _dateTime(order.confirmedAt!),
                                ),
                              if (order.completedAt != null)
                                _detail(
                                  'Completed',
                                  _dateTime(order.completedAt!),
                                ),
                              if (order.declinedAt != null)
                                _detail(
                                  'Declined',
                                  _dateTime(order.declinedAt!),
                                ),
                              if (order.cancelledAt != null) ...[
                                _detail(
                                  'Cancelled',
                                  _dateTime(order.cancelledAt!),
                                ),
                                _detail(
                                  'Cancelled by',
                                  cancelledBy?.fullName ??
                                      'Profile unavailable',
                                ),
                                if (order.cancellationReason.isNotEmpty)
                                  _detail(
                                    'Cancellation reason',
                                    order.cancellationReason,
                                  ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _actions(
                    order: order,
                    isFisherman: isFisherman,
                    isBuyer: isBuyer,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
