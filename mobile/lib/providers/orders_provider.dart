import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/catch_order.dart';
import 'catches_provider.dart';
import 'notifications_provider.dart';

/// Manages direct orders, stock changes, and order notifications.
///
/// Write methods return null on success or an error message on failure.
class OrdersProvider extends ChangeNotifier {
  OrdersProvider({
    required this._catchesProvider,
    required this._notificationsProvider,
  });

  final CatchesProvider _catchesProvider;
  final NotificationsProvider _notificationsProvider;

  final List<CatchOrder> _orders = [];

  int _nextOrderNumber = 1;

  CatchOrder? orderById(String orderId) {
    for (final order in _orders) {
      if (order.id == orderId) {
        return order;
      }
    }

    return null;
  }

  List<CatchOrder> ordersForBuyer(
    String buyerId, {
    OrderStatus? status,
  }) {
    return _sorted(
      _orders.where(
        (order) =>
            order.buyerId == buyerId &&
            (status == null || order.status == status),
      ),
    );
  }

  List<CatchOrder> ordersForFisherman(
    String fishermanId, {
    OrderStatus? status,
    String? listingId,
  }) {
    return _sorted(
      _orders.where(
        (order) =>
            order.fishermanId == fishermanId &&
            (status == null || order.status == status) &&
            (listingId == null || order.listingId == listingId),
      ),
    );
  }

  int pendingCountFor(String fishermanId) {
    return _orders.where(
      (order) =>
          order.fishermanId == fishermanId && order.isPending,
    ).length;
  }

  /// Includes final orders so listing management can preserve history.
  bool hasOrdersForListing(String listingId) {
    return _orders.any(
      (order) => order.listingId == listingId,
    );
  }

  String? submitOrder({
    required AppUser buyer,
    required String listingId,
    required double quantityKg,
    String buyerNote = '',
  }) {
    if (!buyer.isBuyer) {
      return 'Only buyer accounts can place orders.';
    }

    if (!_validQuantity(quantityKg)) {
      return 'Enter a positive quantity with up to 2 decimal places.';
    }

    final listing = _catchesProvider.listingById(listingId);

    if (listing == null) {
      return 'This catch listing is no longer available.';
    }

    if (listing.fishermanId == buyer.id) {
      return 'You cannot order from your own listing.';
    }

    if (!listing.canOrder) {
      return 'This catch is not currently available for ordering.';
    }

    final quantity = _roundTwo(quantityKg);

    if (quantity > _roundTwo(listing.availableQuantityKg)) {
      return 'The requested quantity exceeds the available stock.';
    }

    final total = quantity * listing.pricePerKg;

    if (!total.isFinite || !(total * 100).isFinite) {
      return 'The order amount is too large.';
    }

    final order = CatchOrder(
      id: 'order_${_nextOrderNumber++}',
      listingId: listing.id,
      buyerId: buyer.id,
      fishermanId: listing.fishermanId,
      fishName: listing.fishName,
      quantityKg: quantity,
      pricePerKg: listing.pricePerKg,
      pickupLocation: listing.pickupLocation,
      city: listing.city,
      barangay: listing.barangay,
      createdAt: DateTime.now(),
      buyerNote: buyerNote.trim(),
    );

    // Pending requests do not reserve any stock.
    _orders.add(order);

    _notify(
      recipientId: order.fishermanId,
      order: order,
      type: NotificationType.orderRequest,
      title: 'New order request',
      message: '${buyer.fullName} requested '
          '${_number(order.quantityKg)} kg of ${order.fishName}.',
    );

    notifyListeners();
    return null;
  }

  String? acceptOrder({
    required AppUser fisherman,
    required String orderId,
  }) {
    final index = _indexOf(orderId);

    if (index == -1) {
      return 'This order is no longer available.';
    }

    final order = _orders[index];

    if (!fisherman.isFisherman ||
        order.fishermanId != fisherman.id) {
      return 'You can only manage orders for your own catches.';
    }

    if (!order.isPending) {
      return 'Only pending orders can be accepted.';
    }

    // Recheck current stock because other orders may have been accepted.
    final stockError = _catchesProvider.reserveQuantity(
      listingId: order.listingId,
      quantityKg: order.quantityKg,
    );

    if (stockError != null) {
      return stockError;
    }

    _orders[index] = order.copyWith(
      status: OrderStatus.confirmed,
      confirmedAt: DateTime.now(),
    );

    _notify(
      recipientId: order.buyerId,
      order: order,
      type: NotificationType.orderConfirmed,
      title: 'Order confirmed',
      message: '${fisherman.fullName} accepted your request for '
          '${_number(order.quantityKg)} kg of ${order.fishName}.',
    );

    notifyListeners();
    return null;
  }

  String? declineOrder({
    required AppUser fisherman,
    required String orderId,
  }) {
    final index = _indexOf(orderId);

    if (index == -1) {
      return 'This order is no longer available.';
    }

    final order = _orders[index];

    if (!fisherman.isFisherman ||
        order.fishermanId != fisherman.id) {
      return 'You can only manage orders for your own catches.';
    }

    if (!order.isPending) {
      return 'Only pending orders can be declined.';
    }

    // No stock adjustment: pending orders never reserved stock.
    _orders[index] = order.copyWith(
      status: OrderStatus.declined,
      declinedAt: DateTime.now(),
    );

    _notify(
      recipientId: order.buyerId,
      order: order,
      type: NotificationType.orderDeclined,
      title: 'Order declined',
      message: 'Your request for '
          '${_number(order.quantityKg)} kg of ${order.fishName} '
          'was declined.',
    );

    notifyListeners();
    return null;
  }

  String? cancelOrder({
    required AppUser actor,
    required String orderId,
    String reason = '',
  }) {
    final index = _indexOf(orderId);

    if (index == -1) {
      return 'This order is no longer available.';
    }

    final order = _orders[index];

    final isBuyer = actor.isBuyer && order.buyerId == actor.id;
    final isFisherman =
        actor.isFisherman && order.fishermanId == actor.id;

    if (!isBuyer && !isFisherman) {
      return 'You can only cancel your own transactions.';
    }

    if (!order.isPending && !order.isConfirmed) {
      return 'This order can no longer be cancelled.';
    }

    if (isFisherman && order.isPending) {
      return 'Use Decline for a pending order request.';
    }

    if (order.isConfirmed) {
      final stockError = _catchesProvider.releaseQuantity(
        listingId: order.listingId,
        quantityKg: order.quantityKg,
      );

      if (stockError != null) {
        return stockError;
      }
    }

    _orders[index] = order.copyWith(
      status: OrderStatus.cancelled,
      cancelledAt: DateTime.now(),
      cancelledById: actor.id,
      cancellationReason: reason.trim(),
    );

    _notify(
      recipientId: isBuyer ? order.fishermanId : order.buyerId,
      order: order,
      type: NotificationType.orderCancelled,
      title: 'Order cancelled',
      message: '${actor.fullName} cancelled the order for '
          '${_number(order.quantityKg)} kg of ${order.fishName}.',
    );

    notifyListeners();
    return null;
  }

  /// Call after pickup and payment have been completed.
  String? completeOrder({
    required AppUser fisherman,
    required String orderId,
  }) {
    final index = _indexOf(orderId);

    if (index == -1) {
      return 'This order is no longer available.';
    }

    final order = _orders[index];

    if (!fisherman.isFisherman ||
        order.fishermanId != fisherman.id) {
      return 'You can only complete orders for your own catches.';
    }

    if (!order.isConfirmed) {
      return 'Only confirmed orders can be marked completed.';
    }

    final stockError = _catchesProvider.completeReservedQuantity(
      listingId: order.listingId,
      quantityKg: order.quantityKg,
    );

    if (stockError != null) {
      return stockError;
    }

    _orders[index] = order.copyWith(
      status: OrderStatus.completed,
      completedAt: DateTime.now(),
    );

    _notify(
      recipientId: order.buyerId,
      order: order,
      type: NotificationType.orderCompleted,
      title: 'Order completed',
      message: 'Your order for '
          '${_number(order.quantityKg)} kg of ${order.fishName} '
          'has been marked completed.',
    );

    notifyListeners();
    return null;
  }

  void _notify({
    required String recipientId,
    required CatchOrder order,
    required NotificationType type,
    required String title,
    required String message,
  }) {
    _notificationsProvider.addNotification(
      recipientId: recipientId,
      type: type,
      title: title,
      message: message,
      destination: NotificationDestination.order,
      targetId: order.id,
    );
  }

  bool _validQuantity(double value) {
    if (!value.isFinite || value <= 0) {
      return false;
    }

    final scaled = value * 100;

    if (!scaled.isFinite) {
      return false;
    }

    return (scaled - scaled.roundToDouble()).abs() < 0.000001;
  }

  double _roundTwo(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  String _number(double value) {
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  int _indexOf(String orderId) {
    return _orders.indexWhere(
      (order) => order.id == orderId,
    );
  }

  List<CatchOrder> _sorted(Iterable<CatchOrder> orders) {
    final result = orders.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return List<CatchOrder>.unmodifiable(result);
  }
}