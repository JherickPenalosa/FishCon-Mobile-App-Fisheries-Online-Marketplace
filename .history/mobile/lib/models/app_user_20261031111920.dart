/// The two account types supported by FishCon.
enum UserRole {
  fisherman,
  buyer;

  String get label {
    switch (this) {
      case UserRole.fisherman:
        return 'Fisherman';
      case UserRole.buyer:
        return 'Buyer';
    }
  }
}

/// An account used by the interactive frontend prototype.
///
/// Required information comes from registration.
/// Optional profile information starts as an empty string.
class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.fullName,
    required this.contactNumber,
    required this.password,
    required this.city,
    required this.barangay,
    this.email = '',
    this.photoPath = '',
    this.introduction = '',
    this.usualPickupLocation = '',
    this.businessName = '',
  });

  final String id;
  final UserRole role;
  final String fullName;
  final String contactNumber;

  // Used only for simulated login in this in-memory prototype.
  final String password;

  final String city;
  final String barangay;

  // Optional profile details.
  final String email;
  final String photoPath;
  final String introduction;

  // Fisherman profile detail.
  final String usualPickupLocation;

  // Buyer profile detail.
  final String businessName;

  bool get isFisherman => role == UserRole.fisherman;

  bool get isBuyer => role == UserRole.buyer;

  /// Example: "Barangay 9, Cabadbaran City".
  String get locationLabel {
    return [
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  /// Used for a default profile avatar when no photo is available.
  ///
  /// Example: "Juan Dela Cruz" becomes "JC".
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) {
      return '?';
    }

    final firstInitial = String.fromCharCode(
      words.first.runes.first,
    );

    if (words.length == 1) {
      return firstInitial.toUpperCase();
    }

    final lastInitial = String.fromCharCode(
      words.last.runes.first,
    );

    return '$firstInitial$lastInitial'.toUpperCase();
  }

  /// Creates an updated account while preserving its ID and role.
  ///
  /// Passing an empty string clears an optional field.
  AppUser copyWith({
    String? fullName,
    String? contactNumber,
    String? password,
    String? city,
    String? barangay,
    String? email,
    String? photoPath,
    String? introduction,
    String? usualPickupLocation,
    String? businessName,
  }) {
    return AppUser(
      id: id,
      role: role,
      fullName: fullName ?? this.fullName,
      contactNumber: contactNumber ?? this.contactNumber,
      password: password ?? this.password,
      city: city ?? this.city,
      barangay: barangay ?? this.barangay,
      email: email ?? this.email,
      photoPath: photoPath ?? this.photoPath,
      introduction: introduction ?? this.introduction,
      usualPickupLocation:
          usualPickupLocation ?? this.usualPickupLocation,
      businessName: businessName ?? this.businessName,
    );
  }
}