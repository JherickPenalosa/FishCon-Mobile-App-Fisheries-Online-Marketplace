import '../models/buyer_request.dart';
import 'sample_users.dart';

/// Fictional buyer posts for the interactive prototype.
class SampleBuyerRequests {
  SampleBuyerRequests._();

  static const String bangusRequestId = 'buyer_request_bangus_001';
  static const String tilapiaRequestId = 'buyer_request_tilapia_001';
  static const String galunggongRequestId =
      'buyer_request_galunggong_001';

  /// Creates fresh sample posts with dates relative to app launch.
  static List<BuyerRequest> createWorkingCopy() {
    final now = DateTime.now();

    return [
      BuyerRequest(
        id: bangusRequestId,
        buyerId: SampleUsers.buyerId,
        fishName: 'Bangus',
        quantityNeededKg: 5,
        budgetPerKg: 180,
        city: 'Cabadbaran City',
        barangay: 'Barangay 5',
        description:
            'Nangita ko og 5 kg nga bangus para sa akong baligyaan. '
            'If you have an available catch, please comment with '
            'your price and pickup location. '
            'I can arrange pickup after confirmation.',
        postedAt: now.subtract(const Duration(minutes: 20)),
      ),
      BuyerRequest(
        id: tilapiaRequestId,
        buyerId: SampleUsers.buyerId,
        fishName: 'Tilapia',
        quantityNeededKg: 10,
        city: 'Cabadbaran City',
        barangay: 'Barangay 5',
        description:
            'Looking for 10 kg of tilapia for my fish stall. '
            'Please share your available quantity, price per kilogram, '
            'and expected arrival time. '
            'Pickup will be arranged directly with the fisherman.',
        postedAt: now.subtract(const Duration(hours: 2)),
      ),
      BuyerRequest(
        id: galunggongRequestId,
        buyerId: SampleUsers.buyerId,
        fishName: 'Galunggong',
        quantityNeededKg: 8,
        budgetPerKg: 160,
        city: 'Cabadbaran City',
        barangay: 'Barangay 5',
        description:
            'Previously looking for 8 kg of galunggong. '
            'This request is now closed because I no longer '
            'need additional fish for this purchase.',
        postedAt: now.subtract(const Duration(days: 1)),
        status: BuyerRequestStatus.closed,
      ),
    ];
  }
}