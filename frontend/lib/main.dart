import 'package:flutter/material.dart';

import 'providers/auth_provider.dart';
import 'providers/catches_provider.dart';
import 'providers/reservations_provider.dart';
import 'screens/catch_details_screen.dart';
import 'screens/catch_form_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/my_records_screen.dart';
import 'screens/reservation_details_screen.dart';
import 'screens/reservation_form_screen.dart';
import 'screens/reservations_screen.dart';
import 'screens/workspace_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

/// Owns shared session data and connects the workspace feature screens.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

/// The marketplace can display a catch, its editor, or a reservation form.
enum _MarketplaceForm { none, editCatch, reserveCatch }

class _MyAppState extends State<MyApp> {
  final AuthProvider _authProvider = AuthProvider();
  late final CatchesProvider _catchesProvider;
  late final ReservationsProvider _reservationsProvider;

  // Marketplace navigation.
  String? _selectedCatchId;
  _MarketplaceForm _marketplaceForm = _MarketplaceForm.none;

  // My Records navigation.
  String? _selectedRecordId;
  bool _isRecordFormOpen = false;

  // Buyer orders and fisherman order requests navigation.
  String? _selectedReservationId;

  @override
  void initState() {
    super.initState();
    _catchesProvider = CatchesProvider(authProvider: _authProvider);
    _reservationsProvider = ReservationsProvider(
      authProvider: _authProvider,
      catchesProvider: _catchesProvider,
    );
  }

  // ==========================================================
  // AUTHENTICATION AND SESSION
  // ==========================================================

  /// Reset navigation, not data, after login or logout.
  void _refreshHome() {
    if (!mounted) return;
    setState(() {
      _selectedCatchId = null;
      _marketplaceForm = _MarketplaceForm.none;
      _selectedRecordId = null;
      _isRecordFormOpen = false;
      _selectedReservationId = null;
    });
  }

  bool get _isFisherman =>
      _authProvider.currentUser?.isFisherman ?? false;

  bool _canManageCatch(String listingId) {
    final user = _authProvider.currentUser;
    final listing = _catchesProvider.listingById(listingId);
    return user != null &&
        user.isFisherman &&
        listing != null &&
        listing.belongsTo(user.id);
  }

  bool _canRequestCatch(String listingId) {
    final user = _authProvider.currentUser;
    final listing = _catchesProvider.listingById(listingId);
    return user != null &&
        user.isBuyer &&
        listing != null &&
        listing.isAvailable &&
        !listing.belongsTo(user.id);
  }

  // ==========================================================
  // MARKETPLACE NAVIGATION
  // ==========================================================

  void _openCatch(String listingId) {
    if (!mounted || !_authProvider.isLoggedIn) return;
    if (_catchesProvider.listingById(listingId) == null) return;
    setState(() {
      _selectedCatchId = listingId;
      _marketplaceForm = _MarketplaceForm.none;
    });
  }

  void _closeCatch() {
    if (!mounted) return;
    setState(() {
      _selectedCatchId = null;
      _marketplaceForm = _MarketplaceForm.none;
    });
  }

  void _editMarketplaceCatch(String listingId) {
    if (!mounted || !_canManageCatch(listingId)) return;
    setState(() {
      _selectedCatchId = listingId;
      _marketplaceForm = _MarketplaceForm.editCatch;
    });
  }

  void _openReservationForm(String listingId) {
    if (!mounted || !_canRequestCatch(listingId)) return;
    setState(() {
      _selectedCatchId = listingId;
      _marketplaceForm = _MarketplaceForm.reserveCatch;
    });
  }

  /// Both cancellation and successful submission return to catch details.
  void _closeMarketplaceForm() {
    if (!mounted) return;
    setState(() => _marketplaceForm = _MarketplaceForm.none);
  }

  Widget _buildMarketplace(BuildContext context) {
    final selectedId = _selectedCatchId;
    final form = _marketplaceForm;
    final showForm =
        selectedId != null && form != _MarketplaceForm.none;

    return IndexedStack(
      index: showForm ? 2 : (selectedId == null ? 0 : 1),
      children: [
        MarketplaceScreen(
          key: const ValueKey('marketplace_feed'),
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onCatchSelected: _openCatch,
        ),
        if (selectedId != null)
          CatchDetailsScreen(
            key: ValueKey('marketplace_details_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeCatch,
            onEditCatch: _editMarketplaceCatch,
            onRequestReservation: _openReservationForm,
          ),
        if (selectedId != null && form == _MarketplaceForm.editCatch)
          CatchFormScreen(
            key: ValueKey('marketplace_editor_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeMarketplaceForm,
            onSaved: _closeMarketplaceForm,
          ),
        if (selectedId != null && form == _MarketplaceForm.reserveCatch)
          ReservationFormScreen(
            key: ValueKey('marketplace_reservation_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            reservationsProvider: _reservationsProvider,
            onBack: _closeMarketplaceForm,
            onSaved: _closeMarketplaceForm,
          ),
      ],
    );
  }

  // ==========================================================
  // MY RECORDS NAVIGATION
  // ==========================================================

  void _openRecord(String listingId) {
    if (!mounted || !_canManageCatch(listingId)) return;
    setState(() {
      _selectedRecordId = listingId;
      _isRecordFormOpen = false;
    });
  }

  void _closeRecord() {
    if (!mounted) return;
    setState(() {
      _selectedRecordId = null;
      _isRecordFormOpen = false;
    });
  }

  void _openPostCatch() {
    if (!mounted || !_isFisherman) return;
    setState(() {
      _selectedRecordId = null;
      _isRecordFormOpen = true;
    });
  }

  void _editRecord(String listingId) {
    if (!mounted || !_canManageCatch(listingId)) return;
    setState(() {
      _selectedRecordId = listingId;
      _isRecordFormOpen = true;
    });
  }

  /// Creation returns to the list; editing returns to catch details.
  void _closeRecordForm() {
    if (!mounted) return;
    setState(() => _isRecordFormOpen = false);
  }

  Widget _buildMyRecords(BuildContext context) {
    final selectedId = _selectedRecordId;
    final int activeIndex;
    if (_isRecordFormOpen) {
      activeIndex = selectedId == null ? 1 : 2;
    } else {
      activeIndex = selectedId == null ? 0 : 1;
    }

    return IndexedStack(
      index: activeIndex,
      children: [
        MyRecordsScreen(
          key: const ValueKey('my_records_feed'),
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onCatchSelected: _openRecord,
          onPostCatch: _openPostCatch,
        ),
        if (selectedId != null)
          CatchDetailsScreen(
            key: ValueKey('record_details_$selectedId'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeRecord,
            onEditCatch: _editRecord,
          ),
        if (_isRecordFormOpen)
          CatchFormScreen(
            key: ValueKey('record_form_${selectedId ?? 'new'}'),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeRecordForm,
            onSaved: _closeRecordForm,
          ),
      ],
    );
  }

  // ==========================================================
  // RESERVATION NAVIGATION
  // ==========================================================

  void _openReservation(String reservationId) {
    if (!mounted || !_authProvider.isLoggedIn) return;
    // The provider only returns records visible to the acting account.
    if (_reservationsProvider.reservationById(reservationId) == null) {
      return;
    }
    setState(() => _selectedReservationId = reservationId);
  }

  void _closeReservation() {
    if (!mounted) return;
    setState(() => _selectedReservationId = null);
  }

  Widget _buildReservations(BuildContext context) {
    final selectedId = _selectedReservationId;

    // Retain the list's search and filters when opening reservation details.
    return IndexedStack(
      index: selectedId == null ? 0 : 1,
      children: [
        ReservationsScreen(
          key: const ValueKey('reservations_feed'),
          authProvider: _authProvider,
          reservationsProvider: _reservationsProvider,
          onReservationSelected: _openReservation,
        ),
        if (selectedId != null)
          ReservationDetailsScreen(
            key: ValueKey('reservation_details_$selectedId'),
            reservationId: selectedId,
            authProvider: _authProvider,
            reservationsProvider: _reservationsProvider,
            onBack: _closeReservation,
          ),
      ],
    );
  }

  // ==========================================================
  // PROVIDER CLEANUP
  // ==========================================================

  @override
  void dispose() {
    // Reservations detach guards and auth listeners before catches are disposed.
    _reservationsProvider.dispose();
    _catchesProvider.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  // ==========================================================
  // APPLICATION ROOT
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final user = _authProvider.currentUser;

    return MaterialApp(
      title: 'FishCon | Fresh Catch. Better Market.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: user == null
          ? LandingScreen(
              key: const ValueKey('landing'),
              authProvider: _authProvider,
              heroImagePath: 'assets/images/landing/fishcon_hero.png',
              onAuthenticated: (_) => _refreshHome(),
            )
          : WorkspaceScreen(
              key: ValueKey('workspace_${user.id}'),
              authProvider: _authProvider,
              onLoggedOut: _refreshHome,
              pageBuilders: {
                WorkspaceSection.marketplace: _buildMarketplace,
                if (user.isFisherman)
                  WorkspaceSection.myRecords: _buildMyRecords,
                WorkspaceSection.reservations: _buildReservations,
              },
            ),
    );
  }
}
