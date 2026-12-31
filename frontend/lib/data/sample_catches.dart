import 'package:mobile/data/sample_users.dart' as shared;
import '../models/catch_listing.dart';

/// Default listings for the frontend demonstration.
///
/// Prices and quantities are sample values. These records belong to a demo
/// fisherman, not automatically to whichever account happens to log in.
class SampleCatches {
  const SampleCatches._();

  /// Reuse this ID when creating the corresponding demo fisherman account.
  static const demoFishermanId = shared.SampleUsers.fishermanId;
  static const demoFishermanName = 'Juan S. Dela Cruz';

  static const _city = 'Cabadbaran City';
  static const _barangay = 'Barangay 9';
  static const _pickupLocation = 'Barangay 9 landing area, Cabadbaran City';

  /// Creates fresh records when the shared catches provider is initialized.
  ///
  /// Call once for that provider, not from a screen's build method.
  /// Each call returns a new list with stable listing and owner IDs.
  static List<CatchListing> createWorkingCopy({DateTime? now}) {
    final reference = now ?? DateTime.now();

    return [
      CatchListing(
        id: 'sample_catch_bangus',
        fishermanId: demoFishermanId,
        fishermanName: demoFishermanName,
        fishName: 'Bangus',
        pricePerKg: 180,
        availableKg: 20,
        city: _city,
        barangay: _barangay,
        pickupLocation: _pickupLocation,
        createdAt: reference.subtract(const Duration(minutes: 30)),
        description: 'Fresh bangus available for local pickup. '
            'Request your preferred quantity and confirm pickup details '
            'with the fisherman.',
        imagePaths: const [
          'assets/images/catches/bangus_1.jpg',
          'assets/images/catches/bangus_2.jpg',
          'assets/images/catches/bangus_3.jpg',
        ],
      ),
      CatchListing(
        id: 'sample_catch_tilapia',
        fishermanId: demoFishermanId,
        fishermanName: demoFishermanName,
        fishName: 'Tilapia',
        pricePerKg: 140,
        availableKg: 15,
        city: _city,
        barangay: _barangay,
        pickupLocation: _pickupLocation,
        createdAt: reference.subtract(const Duration(hours: 1)),
        description: 'Tilapia expected at the landing area. '
            'You may request a reservation and arrange pickup after '
            'the fisherman confirms arrival.',
        arrivalStatus: CatchArrivalStatus.expected,
        expectedArrivalAt: reference.add(const Duration(hours: 2)),
        imagePaths: const [
          'assets/images/catches/tilapia_1.jpg',
          'assets/images/catches/tilapia_2.jpg',
          'assets/images/catches/tilapia_3.jpg',
        ],
      ),
      CatchListing(
        id: 'sample_catch_tulingan',
        fishermanId: demoFishermanId,
        fishermanName: demoFishermanName,
        fishName: 'Tulingan',
        pricePerKg: 220,
        availableKg: 12,
        city: _city,
        barangay: _barangay,
        pickupLocation: _pickupLocation,
        createdAt: reference.subtract(const Duration(hours: 2)),
        description: 'Fresh tulingan ready for local pickup. '
            'Check the available quantity and agree on a pickup time '
            'before collecting your order.',
        imagePaths: const [
          'assets/images/catches/tulingan_1.jpg',
          'assets/images/catches/tulingan_2.jpg',
          'assets/images/catches/tulingan_3.jpg',
        ],
      ),
      CatchListing(
        id: 'sample_catch_galunggong',
        fishermanId: demoFishermanId,
        fishermanName: demoFishermanName,
        fishName: 'Galunggong',
        pricePerKg: 160,
        availableKg: 0,
        city: _city,
        barangay: _barangay,
        pickupLocation: _pickupLocation,
        createdAt: reference.subtract(const Duration(days: 1)),
        description: 'This batch of galunggong is sold out. '
            'Please check back for the next catch.',
        // Keep the existing asset spelling: galungong, with one middle "g".
        imagePaths: const [
          'assets/images/catches/galunggong_1.jpg',
          'assets/images/catches/galunggong_2.jpg',
          'assets/images/catches/galunggong_3.jpg',
        ],
      ),
    ];
  }
}