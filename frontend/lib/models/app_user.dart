/// The two account roles supported by FishCon.
enum UserRole {
  fisherman,
  buyer,
}

extension UserRoleLabel on UserRole {
  String get label {
    return switch (this) {
      UserRole.fisherman => 'Fisherman',
      UserRole.buyer => 'Buyer',
    };
  }
}

/// One account in the FishCon frontend prototype.
///
/// Registration validation and login are handled by the account provider.
class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.city,
    required this.barangay,
    required this.contactNumber,
    required this.password,
    this.middleName = '',
    this.suffix = '',
    this.addressLine = '',
    this.email = '',
  });

  final String id;
  final UserRole role;

  final String firstName;
  final String middleName;
  final String lastName;
  final String suffix;

  /// The date of birth. Age is calculated rather than stored.
  final DateTime birthDate;

  final String city;
  final String barangay;

  /// Optional street, purok, sitio, or house details.
  final String addressLine;

  final String contactNumber;

  /// Empty when the user does not provide an email.
  final String email;

  /// Used only for simulated login in the in-memory frontend prototype.
  final String password;

  bool get isFisherman => role == UserRole.fisherman;
  bool get isBuyer => role == UserRole.buyer;
  bool get hasEmail => email.trim().isNotEmpty;

  /// Includes the period, for example "S.".
  String get middleInitial {
    final initial = _initialOf(middleName);
    return initial.isEmpty ? '' : '$initial.';
  }

  /// Example: Juan Santos Dela Cruz Jr. becomes Juan S. Dela Cruz Jr.
  String get fullName {
    return [
      firstName.trim(),
      middleInitial,
      lastName.trim(),
      suffix.trim(),
    ].where((part) => part.isNotEmpty).join(' ');
  }

  /// Initials for an avatar when there is no profile photograph.
  String get initials {
    return '${_initialOf(firstName)}${_initialOf(lastName)}';
  }

  /// Short location suitable for a profile or local matching summary.
  String get location {
    return [
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  /// Full display address assembled from the separate address fields.
  String get address {
    return [
      addressLine.trim(),
      barangay.trim(),
      city.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  int? get age => ageOn(DateTime.now());

  /// Calculates completed years on a calendar date.
  ///
  /// Returns null if the reference date is before the date of birth.
  /// Future birthdates must also be rejected by registration validation.
  int? ageOn(DateTime date) {
    final reference = date.toLocal();
    final birth = birthDate;

    final referenceDay = DateTime(
      reference.year,
      reference.month,
      reference.day,
    );
    final birthDay = DateTime(
      birth.year,
      birth.month,
      birth.day,
    );

    if (referenceDay.isBefore(birthDay)) {
      return null;
    }

    var years = reference.year - birth.year;

    final birthdayHasPassed = reference.month > birth.month ||
        (reference.month == birth.month && reference.day >= birth.day);

    if (!birthdayHasPassed) {
      years--;
    }

    return years;
  }

  /// Updates account details while preserving the account ID and role.
  ///
  /// Pass an empty string to clear an optional text field.
  AppUser copyWith({
    String? firstName,
    String? middleName,
    String? lastName,
    String? suffix,
    DateTime? birthDate,
    String? city,
    String? barangay,
    String? addressLine,
    String? contactNumber,
    String? email,
    String? password,
  }) {
    return AppUser(
      id: id,
      role: role,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      suffix: suffix ?? this.suffix,
      birthDate: birthDate ?? this.birthDate,
      city: city ?? this.city,
      barangay: barangay ?? this.barangay,
      addressLine: addressLine ?? this.addressLine,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  static String _initialOf(String value) {
    final cleaned = value.trim();

    if (cleaned.isEmpty) {
      return '';
    }

    return String.fromCharCode(cleaned.runes.first).toUpperCase();
  }
}
