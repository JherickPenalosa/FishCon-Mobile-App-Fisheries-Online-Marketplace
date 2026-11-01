import '../models/app_user.dart';

/// Fictional accounts for testing FishCon's interactive prototype.
///
/// The shared state creates an editable working list from these defaults.
class SampleUsers {
  SampleUsers._();

  static const String fishermanId = 'user_fisherman_001';
  static const String buyerId = 'user_buyer_001';

  static const List<AppUser> defaults = [
    AppUser(
      id: fishermanId,
      role: UserRole.fisherman,
      firstName: 'Juan',
      middleName: 'Santos',
      lastName: 'Dela Cruz',
      suffix: 'Jr.',
      contactNumber: '09123456789',
      password: 'Fishcon123',
      city: 'Cabadbaran City',
      barangay: 'Barangay 9',
      introduction:
          'Local fisherman offering catch for pickup in Cabadbaran.',
      usualPickupLocation: 'Cabadbaran Fish Landing',
    ),
    AppUser(
      id: buyerId,
      role: UserRole.buyer,
      firstName: 'Maria',
      middleName: 'Reyes',
      lastName: 'Santos',
      contactNumber: '09987654321',
      password: 'Fishcon123',
      city: 'Cabadbaran City',
      barangay: 'Barangay 5',
      introduction:
          'Local fish vendor looking for available catch from fishermen.',
      businessName: 'Maria’s Fish Stall',
    ),
  ];

  /// AppUser objects are immutable, so only the list needs copying.
  ///
  /// Profile edits replace an account using AppUser.copyWith().
  static List<AppUser> createWorkingCopy() {
    return List<AppUser>.of(defaults);
  }
}