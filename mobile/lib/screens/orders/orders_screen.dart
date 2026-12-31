import '../../widgets/action_surface.dart';
import '../../widgets/activity_strip.dart';
import '../../widgets/harbor_banner.dart';
import '../../widgets/workspace_empty_state.dart';
import '../../providers/catches_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/fishcon_app_bar.dart';
import 'order_details_screen.dart';

/// Displays the current account's orders.
///
/// Fishermen see requests for their catches.
/// Buyers see the orders they submitted.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({
    super.key,
    this.listingId,
    this.showBackButton = true,
    this.onMessageParticipant,
  });

  /// Optional filter when opened from a specific catch.
  final String? listingId;

  /// Set false when displayed as a main navigation tab.
  final bool showBackButton;

  final ValueChanged<CatchOrder>? onMessageParticipant;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _selectedStatus;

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

  void _openOrder(CatchOrder order) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailsScreen(
          orderId: order.id,
          onMessageParticipant: widget.onMessageParticipant,
        ),
      ),
    );
  }

  Widget _filters() {
    return Wrap(
      runSpacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: const Text('All'),
            selected: _selectedStatus == null,
            onSelected: (_) {
              setState(() {
                _selectedStatus = null;
              });
            },
          ),
        ),
        for (final status in OrderStatus.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                status == OrderStatus.pending ? 'Pending' : status.label,
              ),
              selected: _selectedStatus == status,
              onSelected: (_) {
                setState(() {
                  _selectedStatus = status;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _orderCard({required CatchOrder order, required bool isFisherman}) {
    final auth = context.read<AuthProvider>();

    final photo = WorkspaceColumns.desktop(context)
        ? context
              .read<CatchesProvider>()
              .listingById(order.listingId)
              ?.photoPaths
              .firstOrNull
        : null;
    final participant = auth.userById(
      isFisherman ? order.buyerId : order.fishermanId,
    );

    return Padding(
      key: ValueKey(order.id),
      padding: const EdgeInsets.only(bottom: 14),
      child: ActionSurface(
        radius: 16,
        onTap: () => _openOrder(order),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (photo != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 72,
                        height: 64,
                        child: CatchPhoto(
                          path: photo,
                          semanticLabel: order.fishName,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.fishName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.status.label,
                          style: TextStyle(
                            color: _statusColor(order.status),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${isFisherman ? 'Buyer' : 'Fisherman'}: '
                '${participant?.fullName ?? 'Profile unavailable'}',
                style: TextStyle(
                  color: context.fishColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_number(order.quantityKg)} kg × '
                '₱${order.pricePerKg.toStringAsFixed(2)}/kg',
                style: TextStyle(
                  color: context.fishColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '₱${order.totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: context.fishColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Requested ${_dateTime(order.createdAt)}',
                style: TextStyle(
                  color: context.fishColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Reference: ${order.id}',
                style: TextStyle(
                  color: context.fishColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View Order',
                    style: TextStyle(
                      color: context.fishColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    color: context.fishColors.primary,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState({required bool isFisherman}) {
    final filtered = _selectedStatus != null;
    return WorkspaceEmptyState(
      icon: Icons.inventory_2_outlined,
      title: filtered ? 'No matching orders' : 'No orders yet',
      message: filtered
          ? 'There are no orders with this status.'
          : isFisherman
          ? 'When buyers request your catch, you can confirm the quantity and arrange pickup here.'
          : 'Choose a catch and submit an order to track its status here.',
      action: filtered
          ? 'Show All Orders'
          : isFisherman
          ? 'Review my catches'
          : 'Browse catches',
      onPressed: () {
        if (filtered) {
          setState(() => _selectedStatus = null);
        } else {
          AccountShell.selectTab(context, isFisherman ? 1 : 0);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final provider = context.watch<OrdersProvider>();
    final isFisherman = user.isFisherman;

    final List<CatchOrder> allOrders;

    if (isFisherman) {
      allOrders = provider.ordersForFisherman(
        user.id,

        listingId: widget.listingId,
      );
    } else {
      allOrders = provider
          .ordersForBuyer(user.id)
          .where(
            (order) =>
                widget.listingId == null || order.listingId == widget.listingId,
          )
          .toList();
    }

    final orders = allOrders
        .where((o) => _selectedStatus == null || o.status == _selectedStatus)
        .toList();
    String count(OrderStatus status) =>
        allOrders.where((o) => o.status == status).length.toString();
    final desktop = WorkspaceColumns.desktop(context);
    final pairs =
        desktop &&
        MediaQuery.sizeOf(context).width >= 1140 &&
        MediaQuery.textScalerOf(context).scale(14) <= 19;
    return Scaffold(
      appBar: FishConAppBar(
        title: isFisherman ? 'Order Requests' : 'My Orders',
        showBackButton: widget.showBackButton,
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
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: orders.isEmpty
                  ? 2
                  : (pairs ? (orders.length + 1) ~/ 2 : orders.length) + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HarborBanner(
                        heading: isFisherman
                            ? 'Manage your catch orders'
                            : 'Track your purchases',
                        description: isFisherman
                            ? 'Review requests, confirm quantities and coordinate pickup.'
                            : 'Check which orders are confirmed and ready for pickup.',
                        symbol: Icons.receipt_long_rounded,
                        actions: [
                          FilledButton.icon(
                            onPressed: () => setState(
                              () => _selectedStatus =
                                  _selectedStatus == OrderStatus.pending
                                  ? null
                                  : OrderStatus.pending,
                            ),
                            icon: const Icon(Icons.schedule, size: 18),
                            label: Text(
                              _selectedStatus == OrderStatus.pending
                                  ? 'See all orders'
                                  : 'Review pending orders',
                            ),
                          ),
                        ],
                      ),
                      ...[
                        ActivityStrip([
                          (
                            Icons.receipt_long_outlined,
                            'Total orders',
                            allOrders.length.toString(),
                          ),
                          (
                            Icons.schedule,
                            'Awaiting confirmation',
                            count(OrderStatus.pending),
                          ),
                          (
                            Icons.local_shipping_outlined,
                            'Awaiting pickup',
                            count(OrderStatus.confirmed),
                          ),
                          (
                            Icons.task_alt,
                            'Completed',
                            count(OrderStatus.completed),
                          ),
                        ]),
                        const SizedBox(height: 16),
                      ],
                      if (widget.listingId != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Showing orders for the selected catch.',
                          style: TextStyle(
                            color: context.fishColors.primary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      if (widget.listingId != null) const SizedBox(height: 20),
                      _filters(),
                      const SizedBox(height: 16),
                      Text(
                        '${orders.length} '
                        '${orders.length == 1 ? 'order' : 'orders'}',
                        style: TextStyle(
                          color: context.fishColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }

                if (orders.isEmpty) {
                  return _emptyState(isFisherman: isFisherman);
                }

                if (pairs) {
                  final start = (index - 1) * 2;
                  return WorkspaceColumns(
                    children: [
                      for (final order in orders.skip(start).take(2))
                        _orderCard(order: order, isFisherman: isFisherman),
                    ],
                  );
                }
                return _orderCard(
                  order: orders[index - 1],
                  isFisherman: isFisherman,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
