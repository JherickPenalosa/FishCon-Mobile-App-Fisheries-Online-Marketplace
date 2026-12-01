
/// Lifecycle of a buyer's reservation request.
enum ReservationStatus {
  pending,
  confirmed,
  declined,
  completed,
  cancelled,
}

extension ReservationStatusLabel on ReservationStatus {
  String get label => switch (this) {
        ReservationStatus.pending => 'Pending',
        ReservationStatus.confirmed => 'Confirmed',
        ReservationStatus.declined => 'Declined',
        ReservationStatus.completed => 'Completed',
        ReservationStatus.cancelled => 'Cancelled',
      };
}

/// Immutable reservation shared by buyer and fisherman screens.
/// Price and pickup details are snapshots taken when the request is made.
/// Authorization and stock changes belong to the reservation provider.
class CatchReservation {
  CatchReservation({
    required String id,
    required String listingId,
    required String buyerId,
    required String buyerName,
    required String fishermanId,
    required String fishermanName,
    required String fishName,
    required this.quantityKg,
    required this.pricePerKg,
    required String pickupLocation,
    required this.createdAt,
    this.status = ReservationStatus.pending,
    this.requestedPickupAt,
    String note = '',
    DateTime? updatedAt,
  })  : id = id.trim(),
        listingId = listingId.trim(),
        buyerId = buyerId.trim(),
        buyerName = buyerName.trim(),
        fishermanId = fishermanId.trim(),
        fishermanName = fishermanName.trim(),
        fishName = fishName.trim(),
        pickupLocation = pickupLocation.trim(),
        note = note.trim(),
        updatedAt = updatedAt ?? createdAt {
    final fields = <String, String>{
      'id': this.id,
      'listingId': this.listingId,
      'buyerId': this.buyerId,
      'buyerName': this.buyerName,
      'fishermanId': this.fishermanId,
      'fishermanName': this.fishermanName,
      'fishName': this.fishName,
      'pickupLocation': this.pickupLocation,
    };

    for (final entry in fields.entries) {
      if (entry.value.isEmpty) {
        throw ArgumentError.value(
          entry.value,
          entry.key,
          'Cannot be empty.',
        );
      }
    }

    if (this.buyerId == this.fishermanId) {
      throw ArgumentError(
        'A buyer cannot reserve their own catch.',
      );
    }

    final scaledQuantity = quantityKg * 100;

    if (!quantityKg.isFinite ||
        quantityKg <= 0 ||
        !scaledQuantity.isFinite ||
        scaledQuantity.roundToDouble() < 1 ||
        (scaledQuantity - scaledQuantity.roundToDouble()).abs() >
            0.000001) {
      throw ArgumentError.value(
        quantityKg,
        'quantityKg',
        'Enter a positive quantity with up to two decimal places.',
      );
    }

    if (!pricePerKg.isFinite ||
        pricePerKg <= 0 ||
        !totalPrice.isFinite) {
      throw ArgumentError.value(
        pricePerKg,
        'pricePerKg',
        'Invalid price.',
      );
    }

    if (this.updatedAt.isBefore(createdAt)) {
      throw ArgumentError(
        'Updated date cannot precede creation date.',
      );
    }
  }

  // ==========================================================
  // RESERVATION INFORMATION
  // ==========================================================

  final String id;
  final String listingId;

  final String buyerId;
  final String buyerName;

  final String fishermanId;
  final String fishermanName;

  final String fishName;

  final double quantityKg;
  final double pricePerKg;

  final String pickupLocation;
  final DateTime? requestedPickupAt;

  final String note;

  final ReservationStatus status;

  final DateTime createdAt;
  final DateTime updatedAt;

  // ==========================================================
  // COMPUTED VALUES
  // ==========================================================

  /// Agreed price in Philippine pesos, before display rounding.
  double get totalPrice => quantityKg * pricePerKg;

  bool belongsToBuyer(String userId) {
    return buyerId == userId;
  }

  bool belongsToFisherman(String userId) {
    return fishermanId == userId;
  }

  bool get isPending =>
      status == ReservationStatus.pending;

  bool get isConfirmed =>
      status == ReservationStatus.confirmed;

  /// Only confirmed reservations hold stock.
  bool get reservesStock => isConfirmed;

  bool get isFinal => switch (status) {
        ReservationStatus.declined ||
        ReservationStatus.completed ||
        ReservationStatus.cancelled =>
          true,
        _ => false,
      };

  // ==========================================================
  // RESERVATION STATUS VALIDATION
  // ==========================================================

  bool canTransitionTo(ReservationStatus next) =>
      switch (status) {
        ReservationStatus.pending =>
          next == ReservationStatus.confirmed ||
              next == ReservationStatus.declined ||
              next == ReservationStatus.cancelled,

        ReservationStatus.confirmed =>
          next == ReservationStatus.completed ||
              next == ReservationStatus.cancelled,

        _ => false,
      };

  // ==========================================================
  // STATUS UPDATE
  // ==========================================================

  /// Returns a new record without changing its original
  /// transaction details.
  ///
  /// The provider must check the acting account and
  /// adjust stock separately.
  CatchReservation transitionTo(
    ReservationStatus next, {
    DateTime? at,
  }) {
    if (!canTransitionTo(next)) {
      throw StateError(
        'Cannot change ${status.label} to ${next.label}.',
      );
    }

    final changedAt = at ?? DateTime.now();

    if (changedAt.isBefore(updatedAt)) {
      throw ArgumentError(
        'Status change cannot precede the previous update.',
      );
    }

    return CatchReservation(
      id: id,
      listingId: listingId,
      buyerId: buyerId,
      buyerName: buyerName,
      fishermanId: fishermanId,
      fishermanName: fishermanName,
      fishName: fishName,
      quantityKg: quantityKg,
      pricePerKg: pricePerKg,
      pickupLocation: pickupLocation,
      requestedPickupAt: requestedPickupAt,
      note: note,
      status: next,
      createdAt: createdAt,
      updatedAt: changedAt,
    );
  }

  // ==========================================================
  // JSON SERIALIZATION
  // ==========================================================

  Map<String, dynamic> toJson() => {
        'id': id,
        'listingId': listingId,
        'buyerId': buyerId,
        'buyerName': buyerName,
        'fishermanId': fishermanId,
        'fishermanName': fishermanName,
        'fishName': fishName,
        'quantityKg': quantityKg,
        'pricePerKg': pricePerKg,
        'pickupLocation': pickupLocation,
        'requestedPickupAt':
            requestedPickupAt?.toUtc().toIso8601String(),
        'note': note,
        'status': status.name,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  factory CatchReservation.fromJson(
    Map<String, dynamic> json,
  ) {
    final pickupAt =
        json['requestedPickupAt'] as String?;

    final updated =
        json['updatedAt'] as String?;

    return CatchReservation(
      id: json['id'] as String,
      listingId: json['listingId'] as String,
      buyerId: json['buyerId'] as String,
      buyerName: json['buyerName'] as String,
      fishermanId: json['fishermanId'] as String,
      fishermanName: json['fishermanName'] as String,
      fishName: json['fishName'] as String,
      quantityKg:
          (json['quantityKg'] as num).toDouble(),
      pricePerKg:
          (json['pricePerKg'] as num).toDouble(),
      pickupLocation:
          json['pickupLocation'] as String,
      requestedPickupAt:
          pickupAt == null ? null : DateTime.parse(pickupAt),
      note: json['note'] as String? ?? '',
      status: ReservationStatus.values.byName(
        json['status'] as String,
      ),
      createdAt:
          DateTime.parse(json['createdAt'] as String),
      updatedAt:
          updated == null ? null : DateTime.parse(updated),
    );
  }
}
