/// Arrival information is separate from listing and order status.
enum CatchArrivalStatus {
  expected,
  arrived;

  String get label {
    return switch (this) {
      CatchArrivalStatus.expected => 'Expected Arrival',
      CatchArrivalStatus.arrived => 'Arrived',
    };
  }
}

/// Availability shown on marketplace cards and catch records.
enum CatchAvailability {
  available,
  fullyReserved,
  soldOut,
  unavailable;

  String get label {
    return switch (this) {
      CatchAvailability.available => 'Available',
      CatchAvailability.fullyReserved => 'Fully reserved',
      CatchAvailability.soldOut => 'Sold out',
      CatchAvailability.unavailable => 'Unavailable',
    };
  }
}

/// One catch listing published by a fisherman.
///
/// Seller details are retrieved using fishermanId so profile changes
/// appear wherever the listing is displayed.
class CatchListing {
  CatchListing({
    required this.id,
    required this.fishermanId,
    required this.fishName,
    required this.pricePerKg,
    required this.totalQuantityKg,
    required this.pickupLocation,
    required this.city,
    required this.barangay,
    required this.arrivalStatus,
    required this.arrivalAt,
    required this.postedAt,
    this.reservedQuantityKg = 0,
    this.soldQuantityKg = 0,
    this.isUnavailable = false,
    this.notes = '',
    List<String> photoPaths = const [],
  }) : photoPaths = List<String>.unmodifiable(photoPaths);

  final String id;
  final String fishermanId;
  final String fishName;

  final double pricePerKg;

  /// Total kilograms assigned to this listing.
  final double totalQuantityKg;

  /// Kilograms held by confirmed orders awaiting completion.
  final double reservedQuantityKg;

  /// Kilograms belonging to completed orders.
  final double soldQuantityKg;

  /// Allows the owner to temporarily stop accepting orders.
  final bool isUnavailable;

  final String pickupLocation;
  final String city;
  final String barangay;

  final CatchArrivalStatus arrivalStatus;

  /// Expected arrival time or actual arrival time, depending on status.
  final DateTime arrivalAt;

  final DateTime postedAt;
  final String notes;

  /// Asset paths or locally selected photo paths, up to three.
  ///
  /// The publishing form and provider will enforce the photo limit.
  final List<String> photoPaths;

  /// Pending requests do not reserve quantity.
  double get availableQuantityKg {
    final remaining =
        totalQuantityKg - reservedQuantityKg - soldQuantityKg;

    return remaining > 0 ? remaining : 0;
  }

  CatchAvailability get availability {
    if (isUnavailable) {
      return CatchAvailability.unavailable;
    }

    if (availableQuantityKg > 0) {
      return CatchAvailability.available;
    }

    if (reservedQuantityKg > 0) {
      return CatchAvailability.fullyReserved;
    }

    return CatchAvailability.soldOut;
  }

  bool get canOrder {
    return availability == CatchAvailability.available;
  }

  bool get hasPhotos => photoPaths.isNotEmpty;

  String get locationLabel {
    return [
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  /// Preserves the listing ID, owner, and original posting date.
  CatchListing copyWith({
    String? fishName,
    double? pricePerKg,
    double? totalQuantityKg,
    double? reservedQuantityKg,
    double? soldQuantityKg,
    bool? isUnavailable,
    String? pickupLocation,
    String? city,
    String? barangay,
    CatchArrivalStatus? arrivalStatus,
    DateTime? arrivalAt,
    String? notes,
    List<String>? photoPaths,
  }) {
    return CatchListing(
      id: id,
      fishermanId: fishermanId,
      fishName: fishName ?? this.fishName,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      totalQuantityKg: totalQuantityKg ?? this.totalQuantityKg,
      reservedQuantityKg:
          reservedQuantityKg ?? this.reservedQuantityKg,
      soldQuantityKg: soldQuantityKg ?? this.soldQuantityKg,
      isUnavailable: isUnavailable ?? this.isUnavailable,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      city: city ?? this.city,
      barangay: barangay ?? this.barangay,
      arrivalStatus: arrivalStatus ?? this.arrivalStatus,
      arrivalAt: arrivalAt ?? this.arrivalAt,
      postedAt: postedAt,
      notes: notes ?? this.notes,
      photoPaths: photoPaths ?? this.photoPaths,
    );
  }
}