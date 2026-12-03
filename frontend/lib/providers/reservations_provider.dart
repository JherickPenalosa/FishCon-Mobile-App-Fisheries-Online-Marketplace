import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/catch_listing.dart';
import '../models/catch_reservation.dart';
import 'auth_provider.dart';
import 'catches_provider.dart';
import 'notifications_provider.dart';

/// Shared, session-only reservation state. Create once at the app root.
class ReservationsProvider extends ChangeNotifier {
  ReservationsProvider({
    required this._authProvider,
    required this._catchesProvider,
    this._notificationsProvider,
  }) {
    _catchesProvider.configureReservationGuards(
      hasOpenReservations: hasOpenReservationsForListing,
      hasConfirmedReservations: hasConfirmedReservationsForListing,
    );
    _authProvider.addListener(_onAccountChanged);
  }

  final AuthProvider _authProvider;
  final CatchesProvider _catchesProvider;
  // Optional until the notification module is connected at the app root.
  final NotificationsProvider? _notificationsProvider;
  final List<CatchReservation> _reservations = [];
  int _nextId = 1;
  bool _changingStock = false;

  static const _busy = 'A stock update is already in progress.';
  static const _accessError = 'Reservation not found or access denied.';
  static const double _stockTolerance = 0.000000001;

  void _onAccountChanged() => notifyListeners();

  @override
  void dispose() {
    _authProvider.removeListener(_onAccountChanged);
    _catchesProvider.clearReservationGuards();
    super.dispose();
  }

  List<CatchReservation> get myOrders {
    final user = _authProvider.currentUser;
    if (user == null || !user.isBuyer) return const [];
    return _newestFirst(
      _reservations.where((r) => r.belongsToBuyer(user.id)),
    );
  }

  List<CatchReservation> get orderRequests {
    final user = _authProvider.currentUser;
    if (user == null || !user.isFisherman) return const [];
    return _newestFirst(
      _reservations.where((r) => r.belongsToFisherman(user.id)),
    );
  }

  CatchReservation? reservationById(String reservationId) {
    final user = _authProvider.currentUser;
    if (user == null) return null;
    final index = _indexOf(reservationId);
    if (index < 0) return null;
    final reservation = _reservations[index];
    final allowed =
        (user.isBuyer && reservation.belongsToBuyer(user.id)) ||
        (user.isFisherman && reservation.belongsToFisherman(user.id));
    return allowed ? reservation : null;
  }

  /// Protects listings with pending or confirmed reservations from deletion.
  bool hasOpenReservationsForListing(String listingId) => _reservations.any(
    (r) => r.listingId == listingId && !r.isFinal,
  );

  bool hasConfirmedReservationsForListing(String listingId) =>
      _reservations.any((r) => r.listingId == listingId && r.isConfirmed);

  /// Returns null on success, or a validation message on failure.
  /// Pending requests do not deduct or reserve stock.
  String? createReservation({
    required String listingId,
    required double quantityKg,
    DateTime? requestedPickupAt,
    String note = '',
  }) {
    if (_changingStock) return _busy;
    final buyer = _authProvider.currentUser;
    if (buyer == null || !buyer.isBuyer) {
      return 'Log in as a buyer to request a reservation.';
    }
    final listing = _catchesProvider.listingById(listingId);
    if (listing == null || !listing.isAvailable) {
      return 'This catch is no longer available.';
    }
    if (listing.belongsTo(buyer.id)) {
      return 'You cannot reserve your own catch.';
    }
    final scaled = quantityKg * 100;
    if (!quantityKg.isFinite ||
        quantityKg <= 0 ||
        !scaled.isFinite ||
        scaled.roundToDouble() < 1 ||
        (scaled - scaled.roundToDouble()).abs() > 0.000001) {
      return 'Enter a positive quantity with up to two decimal places.';
    }
    // Normalize accepted quantities to hundredths of a kilogram.
    final quantity = scaled.roundToDouble() / 100;
    if (quantity - listing.availableKg > _stockTolerance) {
      return 'Requested quantity exceeds the available stock.';
    }
    final now = DateTime.now();
    if (requestedPickupAt != null) {
      if (!requestedPickupAt.isAfter(now)) {
        return 'Choose a pickup time in the future.';
      }
      final expected = listing.expectedArrivalAt;
      if (expected != null && requestedPickupAt.isBefore(expected)) {
        return 'Pickup cannot be scheduled before the expected arrival.';
      }
    }
    if (!(quantity * listing.pricePerKg).isFinite) {
      return 'The total reservation price is invalid.';
    }
    if (_reservations.any((r) =>
        r.listingId == listingId && r.belongsToBuyer(buyer.id) && r.isPending)) {
      return 'You already have a pending request for this catch.';
    }

    final reservation = CatchReservation(
      id: 'reservation_${_nextId++}',
      listingId: listing.id,
      buyerId: buyer.id,
      buyerName: buyer.fullName,
      fishermanId: listing.fishermanId,
      fishermanName: listing.fishermanName,
      fishName: listing.fishName,
      quantityKg: quantity,
      pricePerKg: listing.pricePerKg,
      pickupLocation: listing.pickupLocation,
      requestedPickupAt: requestedPickupAt,
      note: note,
      createdAt: now,
    );
    _reservations.add(reservation);
    _notifyReservationEvent(reservation);
    notifyListeners();
    return null;
  }

  /// Deduct stock only when the owner confirms a pending request.
  String? confirmReservation(String reservationId) {
    if (_changingStock) return _busy;
    final index = _ownerIndex(reservationId);
    if (index < 0) return _accessError;
    final reservation = _reservations[index];
    if (!reservation.isPending) return 'Only pending requests can be accepted.';
    final listing = _catchesProvider.listingById(reservation.listingId);
    if (listing == null ||
        !listing.belongsTo(reservation.fishermanId) ||
        !listing.isAvailable) {
      return 'This catch is no longer available for reservation.';
    }
    final pickup = reservation.requestedPickupAt;
    final expected = listing.expectedArrivalAt;
    if (pickup != null &&
        (!pickup.isAfter(DateTime.now()) ||
            (expected != null && pickup.isBefore(expected)))) {
      return 'The requested pickup time is no longer valid. Decline the request and ask the buyer to submit another.';
    }
    final remaining = listing.availableKg - reservation.quantityKg;
    if (remaining < -_stockTolerance) {
      return 'Insufficient stock to accept this reservation.';
    }
    return _transitionWithStock(
      index: index,
      next: ReservationStatus.confirmed,
      newQuantity: remaining.abs() <= _stockTolerance ? 0.0 : remaining,
    );
  }

  String? declineReservation(String reservationId) {
    if (_changingStock) return _busy;
    final index = _ownerIndex(reservationId);
    if (index < 0) return _accessError;
    return _transition(index, ReservationStatus.declined);
  }

  /// Buyers can cancel pending requests; the owner can cancel confirmed
  /// reservations and return their stock. Final records cannot be changed.
  String? cancelReservation(String reservationId) {
    if (_changingStock) return _busy;
    final reservation = reservationById(reservationId);
    final user = _authProvider.currentUser;
    if (reservation == null || user == null) return _accessError;
    final index = _indexOf(reservationId);
    if (reservation.isPending &&
        user.isBuyer && reservation.belongsToBuyer(user.id)) {
      return _transition(index, ReservationStatus.cancelled);
    }
    if (!reservation.isConfirmed ||
        !user.isFisherman ||
        !reservation.belongsToFisherman(user.id)) {
      return 'Only a buyer can cancel a pending request; contact the fisherman to cancel a confirmed reservation.';
    }
    final listing = _catchesProvider.listingById(reservation.listingId);
    if (listing == null || !listing.belongsTo(reservation.fishermanId)) {
      return 'The catch is missing. Reserved stock cannot be restored.';
    }
    final restored = listing.availableKg + reservation.quantityKg;
    if (!restored.isFinite) return 'The restored quantity is invalid.';
    return _transitionWithStock(
      index: index,
      next: ReservationStatus.cancelled,
      newQuantity: restored,
    );
  }

  /// Stock was deducted at confirmation. Completion must not deduct again.
  String? completeReservation(String reservationId) {
    if (_changingStock) return _busy;
    final index = _ownerIndex(reservationId);
    if (index < 0) return _accessError;
    final reservation = _reservations[index];
    if (!reservation.isConfirmed) return 'Only confirmed reservations can be completed.';
    final listing = _catchesProvider.listingById(reservation.listingId);
    if (listing == null || !listing.belongsTo(reservation.fishermanId)) {
      return 'The original catch could not be found.';
    }
    if (listing.arrivalStatus != CatchArrivalStatus.arrived) {
      return 'Mark the catch as arrived before completing the reservation.';
    }
    return _transition(index, ReservationStatus.completed);
  }

  int _indexOf(String id) => _reservations.indexWhere((r) => r.id == id);

  int _ownerIndex(String id) {
    final user = _authProvider.currentUser;
    final index = _indexOf(id);
    if (user == null ||
        !user.isFisherman ||
        index < 0 ||
        !_reservations[index].belongsToFisherman(user.id)) {
      return -1;
    }
    return index;
  }

  String? _transition(int index, ReservationStatus next) {
    final current = _reservations[index];
    if (!current.canTransitionTo(next)) {
      return 'Cannot change ${current.status.label} to ${next.label}.';
    }
    final updated = current.transitionTo(next);
    _reservations[index] = updated;
    _notifyReservationEvent(updated, previousStatus: current.status);
    notifyListeners();
    return null;
  }

  /// Stage the reservation status before the catch provider notifies listeners.
  /// Roll it back if the owner-only stock update rejects the operation.
  String? _transitionWithStock({
    required int index,
    required ReservationStatus next,
    required double newQuantity,
  }) {
    final current = _reservations[index];
    if (!current.canTransitionTo(next)) {
      return 'Cannot change ${current.status.label} to ${next.label}.';
    }
    final updated = current.transitionTo(next);
    _changingStock = true;
    _reservations[index] = updated;
    try {
      final error = _catchesProvider.updateReservationStock(
        listingId: current.listingId,
        availableKg: newQuantity,
      );
      if (error != null) {
        _reservations[index] = current;
        return error;
      }
    } catch (_) {
      _reservations[index] = current;
      rethrow;
    } finally {
      _changingStock = false;
    }
    // Publish only after the stock update has succeeded.
    _notifyReservationEvent(updated, previousStatus: current.status);
    notifyListeners();
    return null;
  }

  /// Publishes a notification to the other participant after a successful
  /// reservation event. The previous status identifies who cancelled it.
  void _notifyReservationEvent(
    CatchReservation reservation, {
    ReservationStatus? previousStatus,
  }) {
    final notifications = _notificationsProvider;
    if (notifications == null) return;

    final quantity = reservation.quantityKg.toStringAsFixed(2);
    final catchDescription = '$quantity kg of ${reservation.fishName}';
    final (recipientId, type, message) = switch (reservation.status) {
      ReservationStatus.pending => (
        reservation.fishermanId,
        AppNotificationType.reservationRequested,
        '${reservation.buyerName} requested $catchDescription.',
      ),
      ReservationStatus.confirmed => (
        reservation.buyerId,
        AppNotificationType.reservationConfirmed,
        '${reservation.fishermanName} confirmed your reservation for '
            '$catchDescription.',
      ),
      ReservationStatus.declined => (
        reservation.buyerId,
        AppNotificationType.reservationDeclined,
        '${reservation.fishermanName} declined your reservation for '
            '$catchDescription.',
      ),
      ReservationStatus.cancelled when
          previousStatus == ReservationStatus.pending => (
        reservation.fishermanId,
        AppNotificationType.reservationCancelled,
        '${reservation.buyerName} cancelled the pending request for '
            '$catchDescription.',
      ),
      ReservationStatus.cancelled => (
        reservation.buyerId,
        AppNotificationType.reservationCancelled,
        '${reservation.fishermanName} cancelled your confirmed reservation '
            'for $catchDescription.',
      ),
      ReservationStatus.completed => (
        reservation.buyerId,
        AppNotificationType.reservationCompleted,
        'Your reservation for $catchDescription has been completed by '
            '${reservation.fishermanName}.',
      ),
    };

    final error = notifications.createNotification(
      recipientId: recipientId,
      type: type,
      title: type.label,
      message: message,
      targetId: reservation.id,
    );
    // A notification validation error must not cause a successful
    // reservation operation to be reported as failed or retried.
    if (error != null) {
      debugPrint('Reservation notification was not created: $error');
    }
  }

  List<CatchReservation> _newestFirst(Iterable<CatchReservation> source) {
    final sorted = source.toList();
    sorted.sort((a, b) {
      final byDate = b.createdAt.compareTo(a.createdAt);
      return byDate == 0 ? a.id.compareTo(b.id) : byDate;
    });
    return List<CatchReservation>.unmodifiable(sorted);
  }
}
