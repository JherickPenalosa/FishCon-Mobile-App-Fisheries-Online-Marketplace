import 'package:flutter/foundation.dart';

import '../data/sample_catches.dart';
import '../models/app_notification.dart';
import '../models/catch_listing.dart';
import 'auth_provider.dart';
import 'notifications_provider.dart';

/// Shared catch data for the current running session.
///
/// Create once at the app root. Logging out changes the acting account but
/// keeps catch data. Browser refresh or hot restart resets this prototype data.
class CatchesProvider extends ChangeNotifier {
  CatchesProvider({
    required this._authProvider,
    this._notificationsProvider,
  }) : _listings = SampleCatches.createWorkingCopy() {
    _authProvider.addListener(_onAccountChanged);
  }

  final AuthProvider _authProvider;
  // Optional until the notification module is connected at the app root.
  final NotificationsProvider? _notificationsProvider;
  final List<CatchListing> _listings;
  int _nextListingNumber = 1;

  bool Function(String)? _hasOpenReservations;
  bool Function(String)? _hasConfirmedReservations;

  /// Connect once when the shared ReservationsProvider is created.
  /// Before that integration, the prototype has no active reservations.
  void configureReservationGuards({
    required bool Function(String) hasOpenReservations,
    required bool Function(String) hasConfirmedReservations,
  }) {
    _hasOpenReservations = hasOpenReservations;
    _hasConfirmedReservations = hasConfirmedReservations;
  }

  /// Disconnect when the ReservationsProvider is disposed.
  void clearReservationGuards() {
    _hasOpenReservations = null;
    _hasConfirmedReservations = null;
  }

  bool hasOpenReservations(String listingId) =>
      _hasOpenReservations?.call(listingId) ?? false;

  bool hasConfirmedReservations(String listingId) =>
      _hasConfirmedReservations?.call(listingId) ?? false;

  void _onAccountChanged() => notifyListeners();

  @override
  void dispose() {
    _authProvider.removeListener(_onAccountChanged);
    super.dispose();
  }

  /// Available posts from ALL fishermen. No owner filter is applied here.
  List<CatchListing> marketplaceListings({
    String search = '',
    String? city,
    String? barangay,
    CatchArrivalStatus? arrivalStatus,
  }) {
    final query = _normalize(search);
    final selectedCity = _normalize(city ?? '');
    final selectedBarangay = _normalize(barangay ?? '');

    return _newestFirst(_listings.where((listing) {
      if (!listing.isAvailable) return false;
      if (selectedCity.isNotEmpty &&
          _normalize(listing.city) != selectedCity) {
        return false;
      }
      if (selectedBarangay.isNotEmpty &&
          _normalize(listing.barangay) != selectedBarangay) {
        return false;
      }
      if (arrivalStatus != null && listing.arrivalStatus != arrivalStatus) {
        return false;
      }
      if (query.isEmpty) return true;

      final searchable = _normalize([
        listing.fishName,
        listing.fishermanName,
        listing.location,
        listing.pickupLocation,
      ].join(' '));
      return searchable.contains(query);
    }));
  }

  /// All posts belonging to the logged-in fisherman, including sold-out posts.
  List<CatchListing> get myRecords {
    final user = _authProvider.currentUser;
    if (user == null || !user.isFisherman) return const [];
    return _newestFirst(_listings.where((listing) => listing.belongsTo(user.id)));
  }

  CatchListing? listingById(String listingId) {
    for (final listing in _listings) {
      if (listing.id == listingId) return listing;
    }
    return null;
  }

  /// Returns null on success, otherwise a message suitable for the form.
  /// Owner identity and location come from the logged-in account.
  String? createListing({
    required String fishName,
    required double pricePerKg,
    required double availableKg,
    required String pickupLocation,
    required List<String> imagePaths,
    String description = '',
    CatchArrivalStatus arrivalStatus = CatchArrivalStatus.arrived,
    DateTime? expectedArrivalAt,
  }) {
    final user = _authProvider.currentUser;
    if (user == null) return 'Log in before posting a catch.';
    if (!user.isFisherman) return 'Only fishermen can post catches.';

    final error = _validateDetails(
      fishName: fishName,
      pricePerKg: pricePerKg,
      availableKg: availableKg,
      pickupLocation: pickupLocation,
      imagePaths: imagePaths,
      arrivalStatus: arrivalStatus,
      expectedArrivalAt: expectedArrivalAt,
      allowZeroQuantity: false,
      requireFutureArrival: true,
    );
    if (error != null) return error;

    final listing = CatchListing(
      id: _newListingId(),
      fishermanId: user.id,
      fishermanName: user.fullName,
      fishName: fishName,
      pricePerKg: pricePerKg,
      availableKg: availableKg,
      city: user.city,
      barangay: user.barangay,
      pickupLocation: pickupLocation,
      createdAt: DateTime.now(),
      description: description,
      imagePaths: imagePaths,
      arrivalStatus: arrivalStatus,
      expectedArrivalAt: expectedArrivalAt,
    );

    _listings.add(listing);
    _notifyBuyersOfNewCatch(listing);
    notifyListeners();
    return null;
  }

  /// Only a newly created, available catch generates this event.
  /// Location matching uses the existing account-level eligibility helper.
  void _notifyBuyersOfNewCatch(CatchListing listing) {
    final notifications = _notificationsProvider;
    if (kDebugMode) {
      debugPrint('[FishCon notifications] New catch: ${listing.id}');
      debugPrint(
        '[FishCon notifications] Provider connected: ${notifications != null}',
      );
      debugPrint('[FishCon notifications] Catch available: ${listing.isAvailable}');
    }
    if (notifications == null || !listing.isAvailable) return;

    final buyers = _authProvider.buyersInLocation(
      city: listing.city,
      barangay: listing.barangay,
    );
    if (kDebugMode) {
      debugPrint('[FishCon notifications] Matching buyers: ${buyers.length}');
    }

    // Avoid sending the same catch announcement twice to one account.
    final notifiedIds = <String>{};
    for (final buyer in buyers) {
      if (buyer.id == listing.fishermanId || !notifiedIds.add(buyer.id)) {
        continue;
      }

      final error = notifications.createNotification(
        recipientId: buyer.id,
        type: AppNotificationType.newCatch,
        title: 'New catch available',
        message: '${listing.fishermanName} posted '
            '${listing.availableKg.toStringAsFixed(2)} kg of '
            '${listing.fishName} in ${listing.barangay}, ${listing.city}.',
        targetId: listing.id,
      );

      // A notification validation failure must not turn a successful
      // catch creation into a failed submission or encourage a retry.
      if (error != null) {
        debugPrint('New catch notification was not created: $error');
      } else if (kDebugMode) {
        debugPrint('[FishCon notifications] Notification created successfully.');
      }
    }
  }

  /// Changes only the logged-in fisherman's listing.
  /// Omitted fields keep their current values; ID and ownership never change.
  String? updateListing({
    required String listingId,
    String? fishName,
    double? pricePerKg,
    double? availableKg,
    String? pickupLocation,
    String? description,
    List<String>? imagePaths,
    bool? isActive,
    CatchArrivalStatus? arrivalStatus,
    DateTime? expectedArrivalAt,
  }) {
    final index = _ownedIndex(listingId);
    if (index < 0) return _ownershipError;
    final current = _listings[index];
    final nextArrival = arrivalStatus ?? current.arrivalStatus;
    final nextExpected = expectedArrivalAt ?? current.expectedArrivalAt;

    // Preserve the catch identity and pickup terms of open requests.
    if (hasOpenReservations(listingId) &&
        ((fishName != null && fishName.trim() != current.fishName) ||
            (pickupLocation != null &&
                pickupLocation.trim() != current.pickupLocation))) {
      return 'Resolve active reservations before changing the fish name or pickup location.';
    }

    if (hasConfirmedReservations(listingId)) {
      if (availableKg != null && availableKg != current.availableKg) {
        return 'Resolve confirmed reservations before changing stock manually.';
      }

      // Marking an expected catch as arrived is allowed. Moving a confirmed
      // pickup back to expected status or changing its schedule is not.
      if (nextArrival == CatchArrivalStatus.expected &&
          (current.arrivalStatus != CatchArrivalStatus.expected ||
              nextExpected != current.expectedArrivalAt)) {
        return 'Resolve confirmed reservations before changing the expected arrival schedule.';
      }
    }

    final error = _validateDetails(
      fishName: fishName ?? current.fishName,
      pricePerKg: pricePerKg ?? current.pricePerKg,
      availableKg: availableKg ?? current.availableKg,
      pickupLocation: pickupLocation ?? current.pickupLocation,
      imagePaths: imagePaths ?? current.imagePaths,
      arrivalStatus: nextArrival,
      expectedArrivalAt: nextExpected,
      allowZeroQuantity: true,
      requireFutureArrival: expectedArrivalAt != null ||
          (nextArrival == CatchArrivalStatus.expected &&
              current.arrivalStatus != CatchArrivalStatus.expected),
    );
    if (error != null) return error;

    _listings[index] = current.copyWith(
      fishermanName: _authProvider.currentUser?.fullName ?? current.fishermanName,
      fishName: fishName,
      pricePerKg: pricePerKg,
      availableKg: availableKg,
      pickupLocation: pickupLocation,
      description: description,
      imagePaths: imagePaths,
      isActive: isActive,
      arrivalStatus: arrivalStatus,
      expectedArrivalAt: expectedArrivalAt,
    );

    notifyListeners();
    return null;
  }

  /// Internal transaction entry point for ReservationsProvider.
  /// The reservation provider validates the reservation and computes the
  /// new remaining stock before calling this method. Owner checks remain.
  /// Do not call this method from catch management screens.
  String? updateReservationStock({
    required String listingId,
    required double availableKg,
  }) {
    final index = _ownedIndex(listingId);
    if (index < 0) return _ownershipError;
    if (!availableKg.isFinite || availableKg < 0) {
      return 'The remaining stock must be a finite non-negative quantity.';
    }

    final current = _listings[index];
    _listings[index] = current.copyWith(availableKg: availableKg);
    notifyListeners();
    return null;
  }

  /// Pausing preserves stock. Reactivating does not invent replacement stock.
  String? setListingActive({
    required String listingId,
    required bool isActive,
  }) {
    final index = _ownedIndex(listingId);
    if (index < 0) return _ownershipError;
    final listing = _listings[index];

    if (isActive && listing.availableKg == 0) {
      return 'Enter a positive available quantity before reopening this catch.';
    }
    if (listing.isActive == isActive) return null;
    return updateListing(listingId: listingId, isActive: isActive);
  }

  /// Sets the new remaining quantity and reopens the owner's listing.
  /// This replaces the quantity; it does not add to the previous quantity.
  String? restockListing({
    required String listingId,
    required double availableKg,
  }) {
    if (_ownedIndex(listingId) < 0) return _ownershipError;
    if (!availableKg.isFinite || availableKg <= 0) {
      return 'Enter an available quantity greater than zero.';
    }
    return updateListing(
      listingId: listingId,
      availableKg: availableKg,
      isActive: true,
    );
  }

  String? markAsSoldOut(String listingId) {
    return updateListing(listingId: listingId, availableKg: 0);
  }

  String? markAsArrived(String listingId) {
    return updateListing(
      listingId: listingId,
      arrivalStatus: CatchArrivalStatus.arrived,
    );
  }

  String? deleteListing(String listingId) {
    final index = _ownedIndex(listingId);
    if (index < 0) return _ownershipError;
    if (hasOpenReservations(listingId)) {
      return 'Resolve all pending and confirmed reservations before deleting this catch.';
    }
    _listings.removeAt(index);
    notifyListeners();
    return null;
  }

  static const _ownershipError =
      'This catch could not be found or does not belong to your fisherman account.';

  int _ownedIndex(String listingId) {
    final user = _authProvider.currentUser;
    if (user == null || !user.isFisherman) return -1;
    return _listings.indexWhere(
      (listing) => listing.id == listingId && listing.belongsTo(user.id),
    );
  }

  String _newListingId() {
    String id;
    do {
      id = 'catch_${_nextListingNumber++}';
    } while (_listings.any((listing) => listing.id == id));
    return id;
  }

  List<CatchListing> _newestFirst(Iterable<CatchListing> source) {
    final result = source.toList();
    result.sort((a, b) {
      final byDate = b.createdAt.compareTo(a.createdAt);
      return byDate == 0 ? a.id.compareTo(b.id) : byDate;
    });
    return List<CatchListing>.unmodifiable(result);
  }

  static String _normalize(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  String? _validateDetails({
    required String fishName,
    required double pricePerKg,
    required double availableKg,
    required String pickupLocation,
    required List<String> imagePaths,
    required CatchArrivalStatus arrivalStatus,
    required DateTime? expectedArrivalAt,
    required bool allowZeroQuantity,
    required bool requireFutureArrival,
  }) {
    if (fishName.trim().isEmpty) return 'Enter the fish name.';
    if (!pricePerKg.isFinite || pricePerKg <= 0) {
      return 'Enter a price per kilogram greater than zero.';
    }
    if (!availableKg.isFinite ||
        availableKg < 0 ||
        (!allowZeroQuantity && availableKg == 0)) {
      return allowZeroQuantity
          ? 'Enter an available quantity of zero or more.'
          : 'Enter an available quantity greater than zero.';
    }
    if (pickupLocation.trim().isEmpty) return 'Enter the pickup location.';
    if (!imagePaths.any((path) => path.trim().isNotEmpty)) {
      return 'Add at least one catch photo.';
    }
    if (arrivalStatus == CatchArrivalStatus.expected) {
      if (expectedArrivalAt == null) {
        return 'Choose the expected arrival date and time.';
      }
      if (requireFutureArrival &&
          !expectedArrivalAt.isAfter(DateTime.now())) {
        return 'Choose an expected arrival time in the future.';
      }
    }
    return null;
  }
}
