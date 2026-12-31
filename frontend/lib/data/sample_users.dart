import 'package:mobile/data/sample_users.dart' as shared;

import '../models/app_user.dart';

/// Sample accounts for the in-memory FishCon web prototype.
///
/// These details are fictional and are used only for demonstrations.
class SampleUsers {
  const SampleUsers._();

  static const demoBuyerId = shared.SampleUsers.buyerId;
  static const demoPassword = 'FishCon123';

  /// Creates a fresh list when the authentication provider is initialized.
  ///
  /// Call once for that provider, not from a screen's build method.
  /// Stable account IDs keep listings connected to their original owners.
  static List<AppUser> createWorkingCopy() {
    return [
      AppUser(
        id: shared.SampleUsers.fishermanId,
        role: UserRole.fisherman,
        firstName: 'Juan',
        middleName: 'Santos',
        lastName: 'Dela Cruz',
        birthDate: DateTime(1985, 6, 15),
        city: 'Cabadbaran City',
        barangay: 'Barangay 9',
        addressLine: 'Purok 1',
        contactNumber: '09123456789',
        password: demoPassword,
        // Email is optional. Juan can log in with his contact number.
      ),
      AppUser(
        id: demoBuyerId,
        role: UserRole.buyer,
        firstName: 'Maria',
        middleName: 'Reyes',
        lastName: 'Santos',
        birthDate: DateTime(1992, 9, 20),
        city: 'Cabadbaran City',
        barangay: 'Barangay 9',
        addressLine: 'Purok 2',
        contactNumber: '09123456790',
        email: 'maria.buyer@example.com',
        password: demoPassword,
      ),
    ];
  }
}
