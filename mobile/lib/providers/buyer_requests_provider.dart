import 'package:flutter/foundation.dart';

import '../data/sample_buyer_requests.dart';
import '../models/app_user.dart';
import '../models/buyer_request.dart';

/// Manages buyer request posts during the current session.
///
/// Write methods return null on success or an error message on failure.
class BuyerRequestsProvider extends ChangeNotifier {
  final List<BuyerRequest> _requests =
      SampleBuyerRequests.createWorkingCopy();

  int _nextRequestNumber = 1;

  BuyerRequest? requestById(String requestId) {
    for (final request in _requests) {
      if (request.id == requestId) {
        return request;
      }
    }

    return null;
  }

  /// Public request feed.
  ///
  /// Closed posts remain visible unless openOnly is enabled.
  List<BuyerRequest> browseRequests({
    String query = '',
    String location = '',
    bool openOnly = false,
  }) {
    final search = query.trim().toLowerCase();
    final selectedCity = location.trim().toLowerCase();

    return _sorted(
      _requests.where((request) {
        return (search.isEmpty ||
                request.fishName.toLowerCase().contains(search)) &&
            (selectedCity.isEmpty ||
                request.city.trim().toLowerCase() == selectedCity) &&
            (!openOnly || request.isOpen);
      }),
    );
  }

  /// Includes all posts belonging to a buyer, including closed posts.
  List<BuyerRequest> requestsFor(String buyerId) {
    return _sorted(
      _requests.where((request) => request.buyerId == buyerId),
    );
  }

  String? createRequest({
    required AppUser owner,
    required String fishName,
    required double quantityNeededKg,
    required String city,
    required String barangay,
    required String description,
    double? budgetPerKg,
  }) {
    if (!owner.isBuyer) {
      return 'Only buyer accounts can publish fish requests.';
    }

    final error = _validateRequest(
      fishName: fishName,
      quantityNeededKg: quantityNeededKg,
      budgetPerKg: budgetPerKg,
      city: city,
      barangay: barangay,
      description: description,
    );

    if (error != null) {
      return error;
    }

    _requests.add(
      BuyerRequest(
        id: 'buyer_request_registered_${_nextRequestNumber++}',
        buyerId: owner.id,
        fishName: fishName.trim(),
        quantityNeededKg: _roundTwo(quantityNeededKg),
        budgetPerKg:
            budgetPerKg == null ? null : _roundTwo(budgetPerKg),
        city: city.trim(),
        barangay: barangay.trim(),
        description: description.trim(),
        postedAt: DateTime.now(),
      ),
    );

    notifyListeners();
    return null;
  }

  /// Pass null for budgetPerKg to remove an existing optional budget.
  String? updateRequest({
    required AppUser owner,
    required String requestId,
    required String fishName,
    required double quantityNeededKg,
    required double? budgetPerKg,
    required String city,
    required String barangay,
    required String description,
  }) {
    final index = _indexOf(requestId);

    if (index == -1) {
      return 'This buyer request is no longer available.';
    }

    final current = _requests[index];

    if (!owner.isBuyer || current.buyerId != owner.id) {
      return 'You can only edit your own buyer requests.';
    }

    final error = _validateRequest(
      fishName: fishName,
      quantityNeededKg: quantityNeededKg,
      budgetPerKg: budgetPerKg,
      city: city,
      barangay: barangay,
      description: description,
    );

    if (error != null) {
      return error;
    }

    _requests[index] = current.copyWith(
      fishName: fishName.trim(),
      quantityNeededKg: _roundTwo(quantityNeededKg),
      budgetPerKg:
          budgetPerKg == null ? null : _roundTwo(budgetPerKg),
      clearBudget: budgetPerKg == null,
      city: city.trim(),
      barangay: barangay.trim(),
      description: description.trim(),
    );

    notifyListeners();
    return null;
  }

  /// Closing or reopening a request does not alter any orders.
  String? setStatus({
    required AppUser owner,
    required String requestId,
    required BuyerRequestStatus status,
  }) {
    final index = _indexOf(requestId);

    if (index == -1) {
      return 'This buyer request is no longer available.';
    }

    final current = _requests[index];

    if (!owner.isBuyer || current.buyerId != owner.id) {
      return 'You can only manage your own buyer requests.';
    }

    if (current.status == status) {
      return null;
    }

    _requests[index] = current.copyWith(status: status);

    notifyListeners();
    return null;
  }

  String? deleteRequest({
    required AppUser owner,
    required String requestId,
  }) {
    final index = _indexOf(requestId);

    if (index == -1) {
      return 'This buyer request is no longer available.';
    }

    if (!owner.isBuyer || _requests[index].buyerId != owner.id) {
      return 'You can only delete your own buyer requests.';
    }

    _requests.removeAt(index);
    notifyListeners();
    return null;
  }

  String? _validateRequest({
    required String fishName,
    required double quantityNeededKg,
    required double? budgetPerKg,
    required String city,
    required String barangay,
    required String description,
  }) {
    if (fishName.trim().isEmpty) {
      return 'Enter the fish name.';
    }

    if (!_validPositiveAmount(quantityNeededKg)) {
      return 'Enter a positive quantity with up to 2 decimal places.';
    }

    if (budgetPerKg != null && !_validPositiveAmount(budgetPerKg)) {
      return 'Enter a positive budget with up to 2 decimal places, '
          'or leave it empty.';
    }

    if (city.trim().isEmpty || barangay.trim().isEmpty) {
      return 'Enter the city or municipality and barangay.';
    }

    if (description.trim().isEmpty) {
      return 'Describe the fish you are looking for.';
    }

    return null;
  }

  bool _validPositiveAmount(double value) {
    if (!value.isFinite || value <= 0) {
      return false;
    }

    final scaled = value * 100;

    if (!scaled.isFinite) {
      return false;
    }

    return (scaled - scaled.roundToDouble()).abs() < 0.000001;
  }

  double _roundTwo(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  int _indexOf(String requestId) {
    return _requests.indexWhere(
      (request) => request.id == requestId,
    );
  }

  List<BuyerRequest> _sorted(Iterable<BuyerRequest> requests) {
    final result = requests.toList()
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));

    return List<BuyerRequest>.unmodifiable(result);
  }
}