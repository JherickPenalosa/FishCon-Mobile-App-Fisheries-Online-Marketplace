/// Stages of a direct order between a buyer and fisherman.
enum OrderStatus {
  pending,
  confirmed,
  completed,
  declined,
  cancelled;

  String get label {
    return switch (this) {
      OrderStatus.pending => 'Pending Confirmation',
      OrderStatus.confirmed => 'Confirmed',
      OrderStatus.completed => 'Completed',
      OrderStatus.declined => 'Declined',
      OrderStatus.cancelled => 'Cancelled',
    };
  }
}

/// One buyer's order request for a published catch.
///
/// Price, fish name, and pickup details are captured when submitted.
/// Later listing edits do not silently change the order's terms.
class CatchOrder {
  const CatchOrder({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.fishermanId,
    required this.fishName,
    required this.quantityKg,
    required this.pricePerKg,
    required this.pickupLocation,
    required this.city,
    required this.barangay,
    required this.createdAt,
    this.buyerNote = '',
    this.status = OrderStatus.pending,
    this.confirmedAt,
    this.completedAt,
    this.declinedAt,
    this.cancelledAt,
    this.cancelledById,
    this.cancellationReason = '',
  });

  final String id;
  final String listingId;

  /// Account IDs retrieve the participants' latest profile information.
  final String buyerId;
  final String fishermanId;

  // Listing information captured when the order is submitted.
  final String fishName;
  final double quantityKg;
  final double pricePerKg;

  final String pickupLocation;
  final String city;
  final String barangay;
  final String buyerNote;

  final DateTime createdAt;
  final OrderStatus status;

  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? declinedAt;
  final DateTime? cancelledAt;

  final String? cancelledById;
  final String cancellationReason;

  /// Total rounded to two decimal places.
  double get totalAmount {
    return (quantityKg * pricePerKg * 100).roundToDouble() / 100;
  }

  bool get isPending => status == OrderStatus.pending;

  bool get isConfirmed => status == OrderStatus.confirmed;

  /// Only confirmed orders hold stock awaiting pickup.
  bool get reservesStock => isConfirmed;

  /// Buyers may cancel before completion.
  bool get canBuyerCancel => isPending || isConfirmed;

  bool get isFinal {
    return status == OrderStatus.completed ||
        status == OrderStatus.declined ||
        status == OrderStatus.cancelled;
  }

  String get locationLabel {
    return [
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  /// Latest status timestamp, falling back to the submission time.
  DateTime get lastUpdatedAt {
    return switch (status) {
      OrderStatus.pending => createdAt,
      OrderStatus.confirmed => confirmedAt ?? createdAt,
      OrderStatus.completed => completedAt ?? createdAt,
      OrderStatus.declined => declinedAt ?? createdAt,
      OrderStatus.cancelled => cancelledAt ?? createdAt,
    };
  }

  /// Updates order progress while preserving the submitted terms.
  ///
  /// The order provider will validate permissions and transitions.
  CatchOrder copyWith({
    OrderStatus? status,
    DateTime? confirmedAt,
    DateTime? completedAt,
    DateTime? declinedAt,
    DateTime? cancelledAt,
    String? cancelledById,
    String? cancellationReason,
  }) {
    return CatchOrder(
      id: id,
      listingId: listingId,
      buyerId: buyerId,
      fishermanId: fishermanId,
      fishName: fishName,
      quantityKg: quantityKg,
      pricePerKg: pricePerKg,
      pickupLocation: pickupLocation,
      city: city,
      barangay: barangay,
      createdAt: createdAt,
      buyerNote: buyerNote,
      status: status ?? this.status,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      completedAt: completedAt ?? this.completedAt,
      declinedAt: declinedAt ?? this.declinedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancelledById: cancelledById ?? this.cancelledById,
      cancellationReason:
          cancellationReason ?? this.cancellationReason,
    );
  }
}