import '../models/catch_listing.dart';
import 'sample_users.dart';

/// Fictional catch listings for the interactive prototype.
class SampleCatches {
  SampleCatches._();

  static const String bangusId = 'catch_bangus_001';
  static const String tilapiaId = 'catch_tilapia_001';
  static const String galunggongId = 'catch_galunggong_001';
  static const String tulinganId = 'catch_tulingan_001';

  /// Creates a fresh working list whenever the app initializes its data.
  ///
  /// Dates are relative to launch time so examples stay useful.
  /// Photo lists remain empty until actual assets are added.
  static List<CatchListing> createWorkingCopy() {
    final now = DateTime.now();

    return [
      CatchListing(
        id: bangusId,
        fishermanId: SampleUsers.fishermanId,
        fishName: 'Bangus',
        pricePerKg: 180,
        totalQuantityKg: 20,
        pickupLocation: 'Cabadbaran Fish Landing',
        city: 'Cabadbaran City',
        barangay: 'Barangay 9',
        arrivalStatus: CatchArrivalStatus.arrived,
        arrivalAt: now.subtract(const Duration(hours: 1)),
        postedAt: now.subtract(const Duration(minutes: 30)),
        notes:
            'Available for pickup at the landing area. '
            'Please message before coming to arrange collection.',
       
       photoPaths: const [
          'assets/images/catches/bangus_1.jpg',
          'assets/images/catches/bangus_2.jpg',
          'assets/images/catches/bangus_3.jpg',
        ],
      ),
      
      CatchListing(
        id: tilapiaId,
        fishermanId: SampleUsers.fishermanId,
        fishName: 'Tilapia',
        pricePerKg: 140,
        totalQuantityKg: 15,
        pickupLocation: 'Cabadbaran Fish Landing',
        city: 'Cabadbaran City',
        barangay: 'Barangay 9',
        arrivalStatus: CatchArrivalStatus.expected,
        arrivalAt: now.add(const Duration(hours: 2)),
        postedAt: now.subtract(const Duration(hours: 1)),
        notes:
            'Expected to arrive later today. '
            'Pickup can be arranged after arrival.',
      
        photoPaths: const [
          'assets/images/catches/tilapia_1.jpg',
          'assets/images/catches/tilapia_2.jpg',
          'assets/images/catches/tilapia_3.jpg',
        ],
      ),

      CatchListing(
        id: galunggongId,
        fishermanId: SampleUsers.fishermanId,
        fishName: 'Galunggong',
        pricePerKg: 160,
        totalQuantityKg: 12,
        soldQuantityKg: 12,
        pickupLocation: 'Cabadbaran Fish Landing',
        city: 'Cabadbaran City',
        barangay: 'Barangay 9',
        arrivalStatus: CatchArrivalStatus.arrived,
        arrivalAt: now.subtract(const Duration(days: 1, hours: 3)),
        postedAt: now.subtract(const Duration(days: 1, hours: 2)),
        notes: 'All available quantity has been sold.',
        photoPaths: const [
          'assets/images/catches/galunggong_1.jpg',
          'assets/images/catches/galunggong_2.jpg',
          'assets/images/catches/galunggong_3.jpg',
        ],
      ),

      CatchListing(
        id: tulinganId,
        fishermanId: SampleUsers.fishermanId,
        fishName: 'Tulingan',
        pricePerKg: 200,
        totalQuantityKg: 8,
        isUnavailable: true,
        pickupLocation: 'Cabadbaran Fish Landing',
        city: 'Cabadbaran City',
        barangay: 'Barangay 9',
        arrivalStatus: CatchArrivalStatus.arrived,
        arrivalAt: now.subtract(const Duration(hours: 4)),
        postedAt: now.subtract(const Duration(hours: 3)),
        notes:
            'This listing is temporarily unavailable. '
            'Please wait for the fisherman to update its availability.',
        photoPaths: const [
          'assets/images/catches/tulingan_1.jpg',
          'assets/images/catches/tulingan_2.jpg',
          'assets/images/catches/tulingan_3.jpg',
        ],
      ),
    ];
  }
}