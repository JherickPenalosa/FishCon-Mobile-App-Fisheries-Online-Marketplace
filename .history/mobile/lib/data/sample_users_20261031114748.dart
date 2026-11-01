import '../models/app_user.dart';

/// Fictional accounts for testing FishCon's interactive prototype.
///
/// These defaults stay unchanged. The shared state will create its own
/// working list so session changes can reset on a full app restart.
class SampleUsers {
  SampleUsers._();

  static const String fishermanId = 'user_fisherman_001';
  static const String buyerId = 'user_buyer_001';

  static const List<AppUser> defaults = [
    AppUser(
      id: fishermanId,
      role: UserRole.fisherman,
      fullName: 'Juan Dela Cruz',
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
      fullName: 'Maria Santos',
      contactNumber: '09987654321',
      password: 'Fishcon123',
      city: 'Cabadbaran City',
      barangay: 'Barangay 5',
      introduction:
          'Local fish vendor looking for available catch from fishermen.',
      businessName: 'Maria’s Fish Stall',
    ),
  ];

  /// Returns a new editable list containing the default accounts.
  ///
  /// AppUser objects are immutable. Profile edits will replace an account
  /// in this working list using AppUser.copyWith().
  static List<AppUser> createWorkingCopy() {
    return List<AppUser>.of(defaults);
  }
}