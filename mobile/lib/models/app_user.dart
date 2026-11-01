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
class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.firstName,
    required this.lastName,
    required this.contactNumber,
    required this.password,
    required this.city,
    required this.barangay,
    this.middleName = '',
    this.suffix = '',
    this.email = '',
    this.photoPath = '',
    this.introduction = '',
    this.usualPickupLocation = '',
    this.businessName = '',
  });

  final String id;
  final UserRole role;

  final String firstName;
  final String middleName;
  final String lastName;
  final String suffix;

  final String contactNumber;

  // Used only for simulated login in this in-memory prototype.
  final String password;

  final String city;
  final String barangay;

  final String email;
  final String photoPath;
  final String introduction;

  // Fisherman profile detail.
  final String usualPickupLocation;

  // Buyer profile detail.
  final String businessName;

  bool get isFisherman => role == UserRole.fisherman;

  bool get isBuyer => role == UserRole.buyer;

  /// Example: "Santos" becomes "S.".
  ///
  /// An empty middle name produces no initial.
  String get middleInitial {
    final name = middleName.trim();

    if (name.isEmpty) {
      return '';
    }

    final initial = String.fromCharCode(name.runes.first);
    return '${initial.toUpperCase()}.';
  }

  /// Display name used on profiles, listings, comments, and orders.
  ///
  /// Example: "Juan S. Dela Cruz Jr.".
  String get fullName {
    return [
      firstName.trim(),
      middleInitial,
      lastName.trim(),
      suffix.trim(),
    ].where((part) => part.isNotEmpty).join(' ');
  }

  /// Example: "Barangay 9, Cabadbaran City".
  String get locationLabel {
    return [
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  /// Uses the first and last name for the default profile avatar.
  ///
  /// Example: "Juan Dela Cruz" becomes "JD".
  String get initials {
    final result = StringBuffer();

    for (final name in [firstName, lastName]) {
      final trimmed = name.trim();

      if (trimmed.isNotEmpty) {
        result.write(String.fromCharCode(trimmed.runes.first));
      }
    }

    return result.isEmpty ? '?' : result.toString().toUpperCase();
  }

  /// Creates an updated account while preserving its ID and role.
  ///
  /// Passing an empty string clears an optional field.
  AppUser copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    String? suffix,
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
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      suffix: suffix ?? this.suffix,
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