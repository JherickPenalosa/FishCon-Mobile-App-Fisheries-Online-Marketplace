import 'package:flutter/foundation.dart';
import 'package:mobile/providers/auth_provider.dart' as shared;
import 'package:mobile/repositories/repository.dart';

import '../models/app_user.dart';

/// Simulates authentication for the frontend prototype.
///
/// Starts with the sample fisherman and buyer accounts. Accounts and passwords
/// are held in memory only. Logging out keeps all accounts; a browser refresh
/// or app restart removes newly registered accounts and reloads the samples.
class AuthProvider extends ChangeNotifier implements shared.AuthProvider {
  AuthProvider({required this._users});
  final Repository<AppUser> _users;

  String? _currentUserId;

  @override
  AppUser? get currentUser {
    final userId = _currentUserId;
    return userId == null ? null : userById(userId);
  }

  @override
  bool get isLoggedIn => currentUser != null;

  /// Returns buyers registered in the same city and barangay.
  /// Includes both sample and newly registered accounts.
  @override
  List<AppUser> buyersInLocation({
    required String city,
    required String barangay,
  }) {
    String normalizeLocation(String value) =>
        value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

    final normalizedCity = normalizeLocation(city);
    final normalizedBarangay = normalizeLocation(barangay);

    if (normalizedCity.isEmpty || normalizedBarangay.isEmpty) {
      return const <AppUser>[];
    }

    return List<AppUser>.unmodifiable(
      _users.values.where(
        (user) =>
            user.isBuyer &&
            normalizeLocation(user.city) == normalizedCity &&
            normalizeLocation(user.barangay) == normalizedBarangay,
      ),
    );
  }

  @override
  AppUser? userById(String userId) => _users.find(userId);

  /// Converts common Philippine mobile formats to the local 09 format.
  ///
  /// Examples: "+63 912 345 6789" and "639123456789" become "09123456789".
  static String normalizeContactNumber(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'[\s().-]'), '');

    if (cleaned.startsWith('+63')) {
      return '0${cleaned.substring(3)}';
    }

    if (cleaned.startsWith('63') && cleaned.length == 12) {
      return '0${cleaned.substring(2)}';
    }

    return cleaned;
  }

  static bool isValidContactNumber(String value) {
    return RegExp(r'^09\d{9}$').hasMatch(normalizeContactNumber(value));
  }

  static String normalizeEmail(String value) {
    return value.trim().toLowerCase();
  }

  static bool isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(normalizeEmail(value));
  }

  /// Returns null when valid. An empty email is allowed.
  static String? validateEmail(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    return isValidEmail(value)
        ? null
        : 'Enter a valid email address or leave it empty.';
  }

  static String? validateContactNumber(String value) {
    return isValidContactNumber(value)
        ? null
        : 'Enter a valid mobile number, such as 09123456789.';
  }

  static String? validatePassword(String value) {
    if (value.trim().isEmpty || value.length < 8) {
      return 'Use a password with at least 8 characters.';
    }

    return null;
  }

  static String? validateBirthDate(DateTime? value) {
    if (value == null) {
      return 'Select your birthdate.';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final birthDate = DateTime(value.year, value.month, value.day);

    if (birthDate.isAfter(today)) {
      return 'Birthdate cannot be in the future.';
    }

    return null;
  }

  /// Creates an account without automatically logging the user in.
  ///
  /// Returns null on success, or an error message on failure.
  @override
  String? register({
    required UserRole role,
    required String firstName,
    required String lastName,
    DateTime? birthDate,
    required String city,
    required String barangay,
    required String contactNumber,
    required String password,
    required String confirmPassword,
    String middleName = '',
    String suffix = '',
    String addressLine = '',
    String email = '',
  }) {
    if (isLoggedIn) {
      return 'Log out before creating another account.';
    }

    if (firstName.trim().isEmpty) {
      return 'Enter your first name.';
    }

    if (lastName.trim().isEmpty) {
      return 'Enter your last name.';
    }

    if (birthDate == null) return "Enter your birth date.";
    final birthDateError = validateBirthDate(birthDate);
    if (birthDateError != null) {
      return birthDateError;
    }

    if (city.trim().isEmpty) {
      return 'Enter your city or municipality.';
    }

    if (barangay.trim().isEmpty) {
      return 'Enter your barangay.';
    }

    final contactError = validateContactNumber(contactNumber);
    if (contactError != null) {
      return contactError;
    }

    final emailError = validateEmail(email);
    if (emailError != null) {
      return emailError;
    }

    final passwordError = validatePassword(password);
    if (passwordError != null) {
      return passwordError;
    }

    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }

    final normalizedContact = normalizeContactNumber(contactNumber);
    final normalizedEmail = normalizeEmail(email);

    if (_users.values.any((user) => user.contactNumber == normalizedContact)) {
      return 'This contact number already has an account.';
    }

    if (normalizedEmail.isNotEmpty &&
        _users.values.any(
          (user) =>
              user.hasEmail && normalizeEmail(user.email) == normalizedEmail,
        )) {
      return 'This email address already has an account.';
    }

    final account = AppUser(
      id: _users.nextId(),
      role: role,
      firstName: firstName.trim(),
      middleName: middleName.trim(),
      lastName: lastName.trim(),
      suffix: suffix.trim(),
      birthDate: DateTime(birthDate.year, birthDate.month, birthDate.day),
      city: city.trim(),
      barangay: barangay.trim(),
      addressLine: addressLine.trim(),
      contactNumber: normalizedContact,
      email: normalizedEmail,
      password: password,
    );

    _users.add(account);
    notifyListeners();
    return null;
  }

  /// Updates only the authenticated account, without changing its ID or role.
  /// The expected ID protects against submitting a form from another session.
  /// Returns null on success, or an error message on failure.
  /// Changing login identifiers requires the existing account password.
  @override
  String? updateProfile({
    String? expectedUserId,
    required String firstName,
    required String lastName,
    DateTime? birthDate,
    required String city,
    required String barangay,
    required String contactNumber,
    String middleName = '',
    String suffix = '',
    String? addressLine,
    String? introduction,
    String? businessName,
    String? usualPickupLocation,
    String? photoPath,
    String email = '',
    String currentPassword = '',
  }) {
    final current = currentUser;
    if (current == null ||
        (expectedUserId != null && current.id != expectedUserId)) {
      return 'Your account has changed. Reopen your profile and try again.';
    }

    if (firstName.trim().isEmpty) {
      return 'Enter your first name.';
    }
    if (lastName.trim().isEmpty) {
      return 'Enter your last name.';
    }

    birthDate ??= current.birthDate;
    final birthDateError = validateBirthDate(birthDate);
    if (birthDateError != null) {
      return birthDateError;
    }
    if (city.trim().isEmpty) {
      return 'Enter your city or municipality.';
    }
    if (barangay.trim().isEmpty) {
      return 'Enter your barangay.';
    }

    final contactError = validateContactNumber(contactNumber);
    if (contactError != null) {
      return contactError;
    }
    final emailError = validateEmail(email);
    if (emailError != null) {
      return emailError;
    }

    final normalizedContact = normalizeContactNumber(contactNumber);
    final normalizedEmail = normalizeEmail(email);
    final loginIdentifiersChanged =
        normalizedContact != normalizeContactNumber(current.contactNumber) ||
        normalizedEmail != normalizeEmail(current.email);

    if (loginIdentifiersChanged && currentPassword != current.password) {
      return 'Use Account Details on your profile to change your contact number or email with your current password.';
    }

    if (_users.values.any(
      (user) =>
          user.id != current.id &&
          normalizeContactNumber(user.contactNumber) == normalizedContact,
    )) {
      return 'This contact number already has an account.';
    }
    if (normalizedEmail.isNotEmpty &&
        _users.values.any(
          (user) =>
              user.id != current.id &&
              user.hasEmail &&
              normalizeEmail(user.email) == normalizedEmail,
        )) {
      return 'This email address already has an account.';
    }

    // Keep the stable account ID, role and password. Historical listing,
    // reservation and comment snapshots are not rewritten by profile edits.
    _users.update(
      current.copyWith(
        firstName: firstName.trim(),
        middleName: middleName.trim(),
        lastName: lastName.trim(),
        suffix: suffix.trim(),
        birthDate: DateTime(birthDate.year, birthDate.month, birthDate.day),
        city: city.trim(),
        barangay: barangay.trim(),
        addressLine: addressLine?.trim(),
        photoPath: photoPath,
        introduction: introduction?.trim(),
        businessName: businessName?.trim(),
        usualPickupLocation: usualPickupLocation?.trim(),
        contactNumber: normalizedContact,
        email: normalizedEmail,
      ),
    );

    notifyListeners();
    return null;
  }

  /// Changes the authenticated account's password within this demo session.
  /// Returns null on success, or a validation error on failure.
  /// Passwords are compared exactly, consistent with registration and login.
  @override
  String? changePassword({
    required String expectedUserId,
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    final current = currentUser;
    if (current == null || current.id != expectedUserId) {
      return 'Your account has changed. Reopen account security and try again.';
    }

    if (currentPassword.isEmpty) {
      return 'Enter your current password.';
    }
    if (currentPassword != current.password) {
      return 'Your current password is incorrect.';
    }

    final passwordError = validatePassword(newPassword);
    if (passwordError != null) {
      return passwordError;
    }
    if (newPassword == current.password) {
      return 'Choose a password different from your current password.';
    }
    if (newPassword != confirmPassword) {
      return 'New passwords do not match.';
    }

    // Preserve the account ID, role and all other profile information.
    _users.update(current.copyWith(password: newPassword));

    notifyListeners();
    return null;
  }

  /// Accepts either the registered email or contact number.
  ///
  /// Passwords are compared exactly, without trimming or changing their case.
  /// Returns null on success, or an error message on failure.
  @override
  String? login({
    String identifier = '',
    String? contactNumber,
    required String password,
  }) {
    if (isLoggedIn) {
      return 'You are already logged in.';
    }

    final cleanedIdentifier = (contactNumber ?? identifier).trim();

    if (cleanedIdentifier.isEmpty) {
      return 'Enter your email address or contact number.';
    }

    final usesEmail = cleanedIdentifier.contains('@');

    if (usesEmail
        ? !isValidEmail(cleanedIdentifier)
        : !isValidContactNumber(cleanedIdentifier)) {
      return 'Enter a valid email address or mobile number.';
    }

    if (password.isEmpty) {
      return 'Enter your password.';
    }

    final normalizedIdentifier = usesEmail
        ? normalizeEmail(cleanedIdentifier)
        : normalizeContactNumber(cleanedIdentifier);

    for (final user in _users.values) {
      final identifierMatches = usesEmail
          ? user.hasEmail && normalizeEmail(user.email) == normalizedIdentifier
          : user.contactNumber == normalizedIdentifier;

      if (identifierMatches && user.password == password) {
        _currentUserId = user.id;
        notifyListeners();
        return null;
      }
    }

    return 'Incorrect email, contact number, or password.';
  }

  /// Ends the login session without removing registered accounts.
  @override
  void logout() {
    if (_currentUserId == null) {
      return;
    }

    _currentUserId = null;
    notifyListeners();
  }
}
