import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/repository.dart';

/// Manages simulated authentication and accounts during the current session.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required this._users});
  final Repository<AppUser> _users;

  String? _currentUserId;

  AppUser? get currentUser {
    final userId = _currentUserId;

    if (userId == null) {
      return null;
    }

    return userById(userId);
  }

  bool get isLoggedIn => currentUser != null;

  /// Finds buyers whose profile location matches a catch's pickup location.
  ///
  /// Includes sample accounts and accounts registered during this session,
  /// whether or not they are currently logged in.
  ///
  /// Both city and barangay must match. Capitalization and extra whitespace
  /// are ignored, but different spellings are not treated as equivalent.
  /// The returned list cannot be modified directly.
  List<AppUser> buyersInLocation({
    required String city,
    required String barangay,
  }) {
    final normalizedCity = _normalizeLocation(city);
    final normalizedBarangay = _normalizeLocation(barangay);

    if (normalizedCity.isEmpty || normalizedBarangay.isEmpty) {
      return const <AppUser>[];
    }

    return List<AppUser>.unmodifiable(
      _users.values.where(
        (user) =>
            user.isBuyer &&
            _normalizeLocation(user.city) == normalizedCity &&
            _normalizeLocation(user.barangay) == normalizedBarangay,
      ),
    );
  }

  /// Finds the latest account information for a listing, comment, or order.
  ///
  /// Returns null when the account does not exist.
  AppUser? userById(String userId) => _users.find(userId);

  /// Example: "+63 912 345 6789" becomes "09123456789".
  static String normalizeContactNumber(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'[\s()-]'), '');

    if (cleaned.startsWith('+63')) {
      return '0${cleaned.substring(3)}';
    }

    if (cleaned.startsWith('63') && cleaned.length == 12) {
      return '0${cleaned.substring(2)}';
    }

    return cleaned;
  }

  static bool isValidContactNumber(String value) {
    final normalized = normalizeContactNumber(value);
    return RegExp(r'^09\d{9}$').hasMatch(normalized);
  }

  /// Returns null on success, or an error message on failure.
  String? login({required String contactNumber, required String password}) {
    final normalizedNumber = normalizeContactNumber(contactNumber);

    if (!isValidContactNumber(normalizedNumber)) {
      return 'Enter a valid mobile number, such as 09123456789.';
    }

    if (password.isEmpty) {
      return 'Enter your password.';
    }

    AppUser? matchingUser;

    for (final user in _users.values) {
      if (user.contactNumber == normalizedNumber && user.password == password) {
        matchingUser = user;
        break;
      }
    }

    if (matchingUser == null) {
      return 'Incorrect contact number or password.';
    }

    _currentUserId = matchingUser.id;
    notifyListeners();
    return null;
  }

  /// Creates an account without automatically logging the user in.
  ///
  /// Middle name and suffix are optional.
  String? register({
    required UserRole role,
    required String firstName,
    required String lastName,
    required String contactNumber,
    required String city,
    required String barangay,
    required String password,
    required String confirmPassword,
    String middleName = '',
    String suffix = '',
  }) {
    if (isLoggedIn) {
      return 'Log out before creating another account.';
    }

    final detailsError = _validateDetails(
      firstName: firstName,
      lastName: lastName,
      contactNumber: contactNumber,
      city: city,
      barangay: barangay,
    );

    if (detailsError != null) {
      return detailsError;
    }

    if (password.trim().isEmpty || password.length < 8) {
      return 'Use a password with at least 8 characters.';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }

    final normalizedNumber = normalizeContactNumber(contactNumber);

    if (_contactNumberExists(normalizedNumber)) {
      return 'This contact number already has an account.';
    }

    _users.add(
      AppUser(
        id: _users.nextId(),
        role: role,
        firstName: firstName.trim(),
        middleName: middleName.trim(),
        lastName: lastName.trim(),
        suffix: suffix.trim(),
        contactNumber: normalizedNumber,
        password: password,
        city: city.trim(),
        barangay: barangay.trim(),
      ),
    );

    notifyListeners();
    return null;
  }

  /// Updates the logged-in account while preserving its ID and role.
  ///
  /// Pass an empty string to clear an optional profile field.
  String? updateProfile({
    required String firstName,
    required String lastName,
    required String contactNumber,
    required String city,
    required String barangay,
    required String email,
    required String introduction,
    required String usualPickupLocation,
    required String businessName,
    String middleName = '',
    String suffix = '',
    String? photoPath,
  }) {
    final user = currentUser;

    if (user == null) {
      return 'Log in before editing your profile.';
    }

    final detailsError = _validateDetails(
      firstName: firstName,
      lastName: lastName,
      contactNumber: contactNumber,
      city: city,
      barangay: barangay,
    );

    if (detailsError != null) {
      return detailsError;
    }

    final normalizedNumber = normalizeContactNumber(contactNumber);

    if (_contactNumberExists(normalizedNumber, excludingUserId: user.id)) {
      return 'This contact number belongs to another account.';
    }

    final cleanedEmail = email.trim();

    if (cleanedEmail.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\\.[^@\s]+$').hasMatch(cleanedEmail)) {
      return 'Enter a valid email address or leave it empty.';
    }

    _users.update(
      user.copyWith(
        firstName: firstName.trim(),
        middleName: middleName.trim(),
        lastName: lastName.trim(),
        suffix: suffix.trim(),
        contactNumber: normalizedNumber,
        city: city.trim(),
        barangay: barangay.trim(),
        email: cleanedEmail,
        introduction: introduction.trim(),
        usualPickupLocation: user.isFisherman
            ? usualPickupLocation.trim()
            : user.usualPickupLocation,
        businessName: user.isBuyer ? businessName.trim() : user.businessName,
        photoPath: photoPath?.trim(),
      ),
    );

    notifyListeners();
    return null;
  }

  /// Changes credentials only in the active demo repository.
  String? changePassword({
    required String expectedUserId,
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    final user = currentUser;
    if (user == null || user.id != expectedUserId) {
      return 'Your account has changed. Reopen your profile.';
    }
    if (currentPassword.isEmpty || currentPassword != user.password) {
      return 'Your current password is incorrect.';
    }
    if (newPassword.trim().isEmpty || newPassword.length < 8) {
      return 'Use a password with at least 8 characters.';
    }
    if (newPassword == currentPassword) {
      return 'Choose a different password.';
    }
    if (newPassword != confirmPassword) {
      return 'New passwords do not match.';
    }
    _users.update(user.copyWith(password: newPassword));
    notifyListeners();
    return null;
  }

  /// Ends login without removing accounts or other session data.
  void logout() {
    if (_currentUserId == null) {
      return;
    }

    _currentUserId = null;
    notifyListeners();
  }

  static String _normalizeLocation(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _contactNumberExists(
    String normalizedNumber, {
    String? excludingUserId,
  }) {
    return _users.values.any(
      (user) =>
          user.contactNumber == normalizedNumber && user.id != excludingUserId,
    );
  }

  String? _validateDetails({
    required String firstName,
    required String lastName,
    required String contactNumber,
    required String city,
    required String barangay,
  }) {
    if (firstName.trim().isEmpty) {
      return 'Enter your first name.';
    }

    if (lastName.trim().isEmpty) {
      return 'Enter your last name.';
    }

    if (!isValidContactNumber(contactNumber)) {
      return 'Enter a valid mobile number, such as 09123456789.';
    }

    if (city.trim().isEmpty) {
      return 'Enter your city or municipality.';
    }

    if (barangay.trim().isEmpty) {
      return 'Enter your barangay.';
    }

    return null;
  }
}
