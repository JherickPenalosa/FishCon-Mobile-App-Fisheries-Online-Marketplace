import 'package:flutter/foundation.dart';

import '../data/sample_catches.dart';
import '../models/app_user.dart';
import '../models/catch_listing.dart';

/// Manages catch listings during the current session.
///
/// Methods return null on success or an error message on failure.
class CatchesProvider extends ChangeNotifier {
  final List<CatchListing> _listings =
      SampleCatches.createWorkingCopy();

  int _nextListingNumber = 1;

  CatchListing? listingById(String listingId) {
    for (final listing in _listings) {
      if (listing.id == listingId) {
        return listing;
      }
    }

    return null;
  }

  /// Includes all of the fisherman's posts, regardless of availability.
  List<CatchListing> listingsFor(String fishermanId) {
    return _sorted(
      _listings.where(
        (listing) => listing.fishermanId == fishermanId,
      ),
    );
  }

  /// Returns published listings matching the selected search and city.
  ///
  /// Sold-out and fully reserved posts remain visible with their status.
  /// Listings explicitly marked unavailable are hidden.
  List<CatchListing> marketplaceListings({
    String query = '',
    String location = '',
  }) {
    final search = query.trim().toLowerCase();
    final selectedCity = location.trim().toLowerCase();

    return _sorted(
      _listings.where((listing) {
        return !listing.isUnavailable &&
            (search.isEmpty ||
                listing.fishName.toLowerCase().contains(search)) &&
            (selectedCity.isEmpty ||
                listing.city.trim().toLowerCase() == selectedCity);
      }),
    );
  }

  String? publishCatch({
    required AppUser owner,
    required String fishName,
    required double pricePerKg,
    required double totalQuantityKg,
    required String pickupLocation,
    required String city,
    required String barangay,
    required CatchArrivalStatus arrivalStatus,
    required DateTime arrivalAt,
    String notes = '',
    List<String> photoPaths = const [],
  }) {
    if (!owner.isFisherman) {
      return 'Only fisherman accounts can publish catches.';
    }

    final error = _validateListing(
      fishName: fishName,
      pricePerKg: pricePerKg,
      totalQuantityKg: totalQuantityKg,
      pickupLocation: pickupLocation,
      city: city,
      barangay: barangay,
      photoPaths: photoPaths,
    );

    if (error != null) {
      return error;
    }

    _listings.add(
      CatchListing(
        id: 'catch_registered_${_nextListingNumber++}',
        fishermanId: owner.id,
        fishName: fishName.trim(),
        pricePerKg: _roundTwo(pricePerKg),
        totalQuantityKg: _roundTwo(totalQuantityKg),
        pickupLocation: pickupLocation.trim(),
        city: city.trim(),
        barangay: barangay.trim(),
        arrivalStatus: arrivalStatus,
        arrivalAt: arrivalAt,
        postedAt: DateTime.now(),
        notes: notes.trim(),
        photoPaths: photoPaths,
      ),
    );

    notifyListeners();
    return null;
  }

  String? updateCatch({
    required AppUser owner,
    required String listingId,
    required String fishName,
    required double pricePerKg,
    required double totalQuantityKg,
    required String pickupLocation,
    required String city,
    required String barangay,
    required CatchArrivalStatus arrivalStatus,
    required DateTime arrivalAt,
    required String notes,
    required List<String> photoPaths,
  }) {
    final index = _indexOf(listingId);

    if (index == -1) {
      return 'This catch listing is no longer available.';
    }

    final current = _listings[index];

    if (!owner.isFisherman || current.fishermanId != owner.id) {
      return 'You can only edit your own catch listings.';
    }

    final error = _validateListing(
      fishName: fishName,
      pricePerKg: pricePerKg,
      totalQuantityKg: totalQuantityKg,
      pickupLocation: pickupLocation,
      city: city,
      barangay: barangay,
      photoPaths: photoPaths,
    );

    if (error != null) {
      return error;
    }

    final committedQuantity = _roundTwo(
      current.reservedQuantityKg + current.soldQuantityKg,
    );

    if (_roundTwo(totalQuantityKg) < committedQuantity) {
      return 'Total quantity cannot be less than the reserved '
          'and sold quantity of $committedQuantity kg.';
    }

    _listings[index] = current.copyWith(
      fishName: fishName.trim(),
      pricePerKg: _roundTwo(pricePerKg),
      totalQuantityKg: _roundTwo(totalQuantityKg),
      pickupLocation: pickupLocation.trim(),
      city: city.trim(),
      barangay: barangay.trim(),
      arrivalStatus: arrivalStatus,
      arrivalAt: arrivalAt,
      notes: notes.trim(),
      photoPaths: photoPaths,
    );

    notifyListeners();
    return null;
  }

  String? setUnavailable({
    required AppUser owner,
    required String listingId,
    required bool isUnavailable,
  }) {
    final index = _indexOf(listingId);

    if (index == -1) {
      return 'This catch listing is no longer available.';
    }

    final current = _listings[index];

    if (!owner.isFisherman || current.fishermanId != owner.id) {
      return 'You can only manage your own catch listings.';
    }

    if (current.isUnavailable == isUnavailable) {
      return null;
    }

    // Existing reservations remain intact when a listing is hidden.
    _listings[index] = current.copyWith(
      isUnavailable: isUnavailable,
    );

    notifyListeners();
    return null;
  }

  String? deleteCatch({
    required AppUser owner,
    required String listingId,
  }) {
    final index = _indexOf(listingId);

    if (index == -1) {
      return 'This catch listing is no longer available.';
    }

    final current = _listings[index];

    if (!owner.isFisherman || current.fishermanId != owner.id) {
      return 'You can only delete your own catch listings.';
    }

    if (current.reservedQuantityKg > 0 ||
        current.soldQuantityKg > 0) {
      return 'Keep listings with reserved or sold quantities '
          'for transaction records. You can mark them unavailable.';
    }

    _listings.removeAt(index);
    notifyListeners();
    return null;
  }

  /// Stock operation for the order provider when accepting an order.
  ///
  /// Pending requests must not call this method.
  String? reserveQuantity({
    required String listingId,
    required double quantityKg,
  }) {
    final index = _indexOf(listingId);

    if (index == -1) {
      return 'This catch listing is no longer available.';
    }

    if (!_validPositiveAmount(quantityKg)) {
      return 'Enter a positive quantity with up to 2 decimal places.';
    }

    final current = _listings[index];

    if (!current.canOrder) {
      return 'This catch is not currently available for ordering.';
    }

    if (_roundTwo(quantityKg) >
        _roundTwo(current.availableQuantityKg)) {
      return 'There is not enough available quantity.';
    }

    _listings[index] = current.copyWith(
      reservedQuantityKg: _roundTwo(
        current.reservedQuantityKg + quantityKg,
      ),
    );

    notifyListeners();
    return null;
  }

  /// Releases stock when a confirmed order is cancelled.
  String? releaseQuantity({
    required String listingId,
    required double quantityKg,
  }) {
    return _updateReservation(
      listingId: listingId,
      quantityKg: quantityKg,
      completeSale: false,
    );
  }

  /// Moves reserved stock to sold stock after pickup and payment.
  String? completeReservedQuantity({
    required String listingId,
    required double quantityKg,
  }) {
    return _updateReservation(
      listingId: listingId,
      quantityKg: quantityKg,
      completeSale: true,
    );
  }

  String? _updateReservation({
    required String listingId,
    required double quantityKg,
    required bool completeSale,
  }) {
    final index = _indexOf(listingId);

    if (index == -1) {
      return 'This catch listing is no longer available.';
    }

    if (!_validPositiveAmount(quantityKg)) {
      return 'Enter a positive quantity with up to 2 decimal places.';
    }

    final current = _listings[index];

    if (_roundTwo(quantityKg) >
        _roundTwo(current.reservedQuantityKg)) {
      return 'The quantity exceeds the reserved stock.';
    }

    _listings[index] = current.copyWith(
      reservedQuantityKg: _roundTwo(
        current.reservedQuantityKg - quantityKg,
      ),
      soldQuantityKg: completeSale
          ? _roundTwo(current.soldQuantityKg + quantityKg)
          : current.soldQuantityKg,
    );

    notifyListeners();
    return null;
  }

  String? _validateListing({
    required String fishName,
    required double pricePerKg,
    required double totalQuantityKg,
    required String pickupLocation,
    required String city,
    required String barangay,
    required List<String> photoPaths,
  }) {
    if (fishName.trim().isEmpty) {
      return 'Enter the fish name.';
    }

    if (!_validPositiveAmount(pricePerKg)) {
      return 'Enter a positive price with up to 2 decimal places.';
    }

    if (!_validPositiveAmount(totalQuantityKg)) {
      return 'Enter a positive quantity with up to 2 decimal places.';
    }

    if (pickupLocation.trim().isEmpty) {
      return 'Enter the pickup or landing location.';
    }

    if (city.trim().isEmpty || barangay.trim().isEmpty) {
      return 'Enter the city or municipality and barangay.';
    }

    if (photoPaths.length > 3) {
      return 'You can add up to 3 catch photos.';
    }

    if (photoPaths.any((path) => path.trim().isEmpty)) {
      return 'Remove or replace the invalid photo.';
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

  int _indexOf(String listingId) {
    return _listings.indexWhere(
      (listing) => listing.id == listingId,
    );
  }

  List<CatchListing> _sorted(Iterable<CatchListing> listings) {
    final result = listings.toList()
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));

    return List<CatchListing>.unmodifiable(result);
  }
}