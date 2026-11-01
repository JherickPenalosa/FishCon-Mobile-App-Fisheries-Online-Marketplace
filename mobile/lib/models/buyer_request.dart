/// Buyers control whether their request is still accepting responses.
enum BuyerRequestStatus {
  open,
  closed;

  String get label {
    return switch (this) {
      BuyerRequestStatus.open => 'Open',
      BuyerRequestStatus.closed => 'Closed',
    };
  }
}

/// One buyer's public request for fish.
///
/// Fishermen can respond to the post, but responses do not
/// create orders or reserve catch quantities.
class BuyerRequest {
  const BuyerRequest({
    required this.id,
    required this.buyerId,
    required this.fishName,
    required this.quantityNeededKg,
    required this.city,
    required this.barangay,
    required this.description,
    required this.postedAt,
    this.budgetPerKg,
    this.status = BuyerRequestStatus.open,
  });

  final String id;

  /// Links the request to the buyer's latest profile information.
  final String buyerId;

  final String fishName;
  final double quantityNeededKg;

  /// Optional buying budget per kilogram.
  ///
  /// This is not a guaranteed transaction price.
  final double? budgetPerKg;

  final String city;
  final String barangay;
  final String description;
  final DateTime postedAt;
  final BuyerRequestStatus status;

  bool get isOpen => status == BuyerRequestStatus.open;

  bool get hasBudget => budgetPerKg != null;

  String get locationLabel {
    return [
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  /// Preserves the request ID, owner, and original posting date.
  BuyerRequest copyWith({
    String? fishName,
    double? quantityNeededKg,
    double? budgetPerKg,
    bool clearBudget = false,
    String? city,
    String? barangay,
    String? description,
    BuyerRequestStatus? status,
  }) {
    return BuyerRequest(
      id: id,
      buyerId: buyerId,
      fishName: fishName ?? this.fishName,
      quantityNeededKg: quantityNeededKg ?? this.quantityNeededKg,
      budgetPerKg:
          clearBudget ? null : budgetPerKg ?? this.budgetPerKg,
      city: city ?? this.city,
      barangay: barangay ?? this.barangay,
      description: description ?? this.description,
      postedAt: postedAt,
      status: status ?? this.status,
    );
  }
}