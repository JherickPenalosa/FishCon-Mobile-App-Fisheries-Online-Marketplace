import 'package:mobile/models/app_user.dart' as shared;
export 'package:mobile/models/app_user.dart' show UserRole;

class AppUser extends shared.AppUser {
  const AppUser({
    required super.id,
    required super.role,
    required super.firstName,
    required super.lastName,
    required this.birthDate,
    required super.city,
    required super.barangay,
    required super.contactNumber,
    required super.password,
    super.middleName,
    super.suffix,
    this.addressLine = '',
    super.photoPath,
    super.businessName,
    super.usualPickupLocation,
    super.introduction,
    super.email,
  });

  final DateTime birthDate;
  final String addressLine;
  bool get hasEmail => email.trim().isNotEmpty;
  String get location => locationLabel;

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
    final birthDay = DateTime(birth.year, birth.month, birth.day);

    if (referenceDay.isBefore(birthDay)) {
      return null;
    }

    var years = reference.year - birth.year;

    final birthdayHasPassed =
        reference.month > birth.month ||
        (reference.month == birth.month && reference.day >= birth.day);

    if (!birthdayHasPassed) {
      years--;
    }

    return years;
  }

  /// Updates account details while preserving the account ID and role.
  ///
  /// Pass an empty string to clear an optional text field.
  @override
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
    String? photoPath,
    String? businessName,
    String? usualPickupLocation,
    String? introduction,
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
      photoPath: photoPath ?? this.photoPath,
      businessName: businessName ?? this.businessName,
      usualPickupLocation: usualPickupLocation ?? this.usualPickupLocation,
      introduction: introduction ?? this.introduction,
      password: password ?? this.password,
    );
  }
}
