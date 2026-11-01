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
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    final time = TimeOfDay.fromDateTime(local).format(context);

    return '${local.day}/${local.month}/${local.year} · $time';
  }

  Color _statusColor(OrderStatus status) {
    return switch (status) {
      OrderStatus.pending => AppColors.warning,
      OrderStatus.confirmed => AppColors.primary,
      OrderStatus.completed => AppColors.success,
      OrderStatus.declined => AppColors.error,
      OrderStatus.cancelled => AppColors.textMuted,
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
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
                  status == OrderStatus.pending
                      ? 'Pending'
                      : status.label,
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
      ),
    );
  }

  Widget _orderCard({
    required CatchOrder order,
    required bool isFisherman,
  }) {
    final auth = context.read<AuthProvider>();

    final participant = auth.userById(
      isFisherman ? order.buyerId : order.fishermanId,
    );

    return Padding(
      key: ValueKey(order.id),
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openOrder(order),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const SizedBox(height: 14),
                Text(
                  '${isFisherman ? 'Buyer' : 'Fisherman'}: '
                  '${participant?.fullName ?? 'Profile unavailable'}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_number(order.quantityKg)} kg × '
                  '₱${order.pricePerKg.toStringAsFixed(2)}/kg',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '₱${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Requested ${_dateTime(order.createdAt)}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Reference: ${order.id}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'View Order',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState({
    required bool isFisherman,
  }) {
    final filtered = _selectedStatus != null;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 40,
      ),
      child: Column(
        children: [
          Text(
            filtered ? 'No matching orders' : 'No orders yet',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            filtered
                ? 'There are no orders with this status.'
                : isFisherman
                    ? 'Buyer requests for your catches will appear here.'
                    : 'Orders you submit through catch listings '
                        'will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (filtered) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedStatus = null;
                });
              },
              child: const Text('Show All Orders'),
            ),
          ],
        ],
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

    final provider = context.watch<OrdersProvider>();
    final isFisherman = user.isFisherman;

    final List<CatchOrder> orders;

    if (isFisherman) {
      orders = provider.ordersForFisherman(
        user.id,
        status: _selectedStatus,
        listingId: widget.listingId,
      );
    } else {
      orders = provider
          .ordersForBuyer(
            user.id,
            status: _selectedStatus,
          )
          .where(
            (order) =>
                widget.listingId == null ||
                order.listingId == widget.listingId,
          )
          .toList();
    }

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
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: orders.isEmpty ? 2 : orders.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isFisherman
                            ? 'Manage orders for your catches.'
                            : 'Track your requests and confirmed orders.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      if (widget.listingId != null) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Showing orders for the selected catch.',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _filters(),
                      const SizedBox(height: 16),
                      Text(
                        '${orders.length} '
                        '${orders.length == 1 ? 'order' : 'orders'}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }

                if (orders.isEmpty) {
                  return _emptyState(
                    isFisherman: isFisherman,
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