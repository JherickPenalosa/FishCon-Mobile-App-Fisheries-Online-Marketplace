/// Availability is calculated from the remaining quantity and active flag.
enum CatchAvailability {
  available,
  soldOut,
  unavailable,
}

extension CatchAvailabilityLabel on CatchAvailability {
  String get label => switch (this) {
        CatchAvailability.available => 'Available',
        CatchAvailability.soldOut => 'Sold out',
        CatchAvailability.unavailable => 'Unavailable',
      };
}

/// Arrival and availability are separate: an expected catch can accept requests.
enum CatchArrivalStatus {
  arrived,
  expected,
}

extension CatchArrivalStatusLabel on CatchArrivalStatus {
  String get label => switch (this) {
        CatchArrivalStatus.arrived => 'Arrived',
        CatchArrivalStatus.expected => 'Expected arrival',
      };
}

/// One catch shared by Marketplace, My Records, and catch details.
///
/// This model does not save data or send notifications by itself.
class CatchListing {
  CatchListing({
    required String id,
    required String fishermanId,
    required String fishermanName,
    required String fishName,
    required this.pricePerKg,
    required this.availableKg,
    required String city,
    required String barangay,
    required String pickupLocation,
    required this.createdAt,
    String description = '',
    List<String> imagePaths = const [],
    this.isActive = true,
    this.arrivalStatus = CatchArrivalStatus.arrived,
    DateTime? expectedArrivalAt,
  })  : id = id.trim(),
        fishermanId = fishermanId.trim(),
        fishermanName = fishermanName.trim(),
        fishName = fishName.trim(),
        city = city.trim(),
        barangay = barangay.trim(),
        pickupLocation = pickupLocation.trim(),
        description = description.trim(),
        imagePaths = List<String>.unmodifiable(
          imagePaths.map((path) => path.trim()).where((path) => path.isNotEmpty),
        ),
        expectedArrivalAt = arrivalStatus == CatchArrivalStatus.arrived
            ? null
            : expectedArrivalAt {
    final requiredFields = <String, String>{
      'id': this.id,
      'fishermanId': this.fishermanId,
      'fishermanName': this.fishermanName,
      'fishName': this.fishName,
      'city': this.city,
      'barangay': this.barangay,
      'pickupLocation': this.pickupLocation,
    };

    for (final entry in requiredFields.entries) {
      if (entry.value.isEmpty) {
        throw ArgumentError.value(entry.value, entry.key, 'Cannot be empty.');
      }
    }

    if (!pricePerKg.isFinite || pricePerKg <= 0) {
      throw ArgumentError.value(
        pricePerKg,
        'pricePerKg',
        'Must be a finite number greater than zero.',
      );
    }

    if (!availableKg.isFinite || availableKg < 0) {
      throw ArgumentError.value(
        availableKg,
        'availableKg',
        'Must be a finite number of zero or more.',
      );
    }

    if (arrivalStatus == CatchArrivalStatus.expected &&
        this.expectedArrivalAt == null) {
      throw ArgumentError(
        'An expected arrival date and time are required for an expected catch.',
      );
    }
  }

  final String id;

  /// Account ID used for ownership checks. Never use the display name instead.
  final String fishermanId;

  /// Display-name snapshot, also usable for sample listings.
  final String fishermanName;
  final String fishName;

  /// Prices are in Philippine pesos per kilogram.
  final double pricePerKg;

  /// Quantity still available. Zero means sold out.
  final double availableKg;

  final String city;
  final String barangay;
  final String pickupLocation;
  final String description;
  final DateTime createdAt;

  /// Bundled asset paths or image references supplied by the web photo picker.
  /// The list is copied and cannot be modified directly.
  final List<String> imagePaths;

  /// Lets the owner temporarily stop accepting requests without deleting a post.
  final bool isActive;
  final CatchArrivalStatus arrivalStatus;
  final DateTime? expectedArrivalAt;

  String get location => '$barangay, $city';

  String? get mainImagePath => imagePaths.isEmpty ? null : imagePaths.first;

  bool belongsTo(String userId) => fishermanId == userId;

  CatchAvailability get availability {
    if (availableKg == 0) return CatchAvailability.soldOut;
    return isActive
        ? CatchAvailability.available
        : CatchAvailability.unavailable;
  }

  bool get isAvailable => availability == CatchAvailability.available;
  bool get isSoldOut => availability == CatchAvailability.soldOut;

  /// Returns an updated listing while preserving its ID, owner, and post date.
  ///
  /// Marking a catch arrived clears its expected-arrival date.
  /// An empty description or image list clears that optional field.
  CatchListing copyWith({
    String? fishermanName,
    String? fishName,
    double? pricePerKg,
    double? availableKg,
    String? city,
    String? barangay,
    String? pickupLocation,
    String? description,
    List<String>? imagePaths,
    bool? isActive,
    CatchArrivalStatus? arrivalStatus,
    DateTime? expectedArrivalAt,
  }) {
    return CatchListing(
      id: id,
      fishermanId: fishermanId,
      fishermanName: fishermanName ?? this.fishermanName,
      fishName: fishName ?? this.fishName,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      availableKg: availableKg ?? this.availableKg,
      city: city ?? this.city,
      barangay: barangay ?? this.barangay,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      createdAt: createdAt,
      description: description ?? this.description,
      imagePaths: imagePaths ?? this.imagePaths,
      isActive: isActive ?? this.isActive,
      arrivalStatus: arrivalStatus ?? this.arrivalStatus,
      expectedArrivalAt: expectedArrivalAt ?? this.expectedArrivalAt,
    );
  }

  /// JSON-compatible data for sample files or future local persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fishermanId': fishermanId,
      'fishermanName': fishermanName,
      'fishName': fishName,
      'pricePerKg': pricePerKg,
      'availableKg': availableKg,
      'city': city,
      'barangay': barangay,
      'pickupLocation': pickupLocation,
      'description': description,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'imagePaths': imagePaths.toList(),
      'isActive': isActive,
      'arrivalStatus': arrivalStatus.name,
      'expectedArrivalAt': expectedArrivalAt?.toUtc().toIso8601String(),
    };
  }

  factory CatchListing.fromJson(Map<String, dynamic> json) {
    final expectedArrival = json['expectedArrivalAt'] as String?;
    final images = json['imagePaths'] as List<dynamic>?;

    return CatchListing(
      id: json['id'] as String,
      fishermanId: json['fishermanId'] as String,
      fishermanName: json['fishermanName'] as String,
      fishName: json['fishName'] as String,
      pricePerKg: (json['pricePerKg'] as num).toDouble(),
      availableKg: (json['availableKg'] as num).toDouble(),
      city: json['city'] as String,
      barangay: json['barangay'] as String,
      pickupLocation: json['pickupLocation'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      description: json['description'] as String? ?? '',
      imagePaths: images == null ? const [] : List<String>.from(images),
      isActive: json['isActive'] as bool? ?? true,
      arrivalStatus: CatchArrivalStatus.values.byName(
        json['arrivalStatus'] as String? ?? 'arrived',
      ),
      expectedArrivalAt:
          expectedArrival == null ? null : DateTime.parse(expectedArrival),
    );
  }
}