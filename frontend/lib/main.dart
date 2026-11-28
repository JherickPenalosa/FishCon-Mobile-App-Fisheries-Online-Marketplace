import 'package:flutter/material.dart';

import 'providers/auth_provider.dart';
import 'providers/catches_provider.dart';
import 'screens/catch_details_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/my_records_screen.dart';
import 'screens/workspace_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

/// Owns the shared session data and connects the workspace screens.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // These providers live across logout and account switches.
  final AuthProvider _authProvider = AuthProvider();
  late final CatchesProvider _catchesProvider;

  String? _selectedCatchId;
  String? _selectedRecordId;

  @override
  void initState() {
    super.initState();
    _catchesProvider = CatchesProvider(authProvider: _authProvider);
  }

  /// Login calls this after its dialog closes. Logout calls it after sign-out.
  void _refreshHome() {
    if (!mounted) return;
    setState(() {
      _selectedCatchId = null;
      _selectedRecordId = null;
    });
  }

  void _openCatch(String listingId) {
    if (!mounted || !_authProvider.isLoggedIn) return;
    setState(() => _selectedCatchId = listingId);
  }

  void _closeCatch() {
    if (!mounted) return;
    setState(() => _selectedCatchId = null);
  }

  Widget _buildMarketplace(BuildContext context) {
    final selectedId = _selectedCatchId;

    // Keep the feed mounted while viewing details so its search, filters,
    // and scroll position remain available when returning to the listings.
    return IndexedStack(
      index: selectedId == null ? 0 : 1,
      children: [
        MarketplaceScreen(
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onCatchSelected: _openCatch,
        ),
        if (selectedId != null)
          CatchDetailsScreen(
            key: ValueKey(selectedId),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeCatch,
          ),
      ],
    );
  }

  void _openRecord(String listingId) {
    final user = _authProvider.currentUser;
    final listing = _catchesProvider.listingById(listingId);
    if (!mounted ||
        user == null ||
        !user.isFisherman ||
        listing == null ||
        !listing.belongsTo(user.id)) {
      return;
    }
    setState(() => _selectedRecordId = listingId);
  }

  void _closeRecord() {
    if (!mounted) return;
    setState(() => _selectedRecordId = null);
  }

  Widget _buildMyRecords(BuildContext context) {
    final selectedId = _selectedRecordId;

    // Records keep their own selection and filters, separate from Marketplace.
    return IndexedStack(
      index: selectedId == null ? 0 : 1,
      children: [
        MyRecordsScreen(
          authProvider: _authProvider,
          catchesProvider: _catchesProvider,
          onCatchSelected: _openRecord,
        ),
        if (selectedId != null)
          CatchDetailsScreen(
            key: ValueKey(selectedId),
            listingId: selectedId,
            authProvider: _authProvider,
            catchesProvider: _catchesProvider,
            onBack: _closeRecord,
          ),
      ],
    );
  }

  @override
  void dispose() {
    // CatchesProvider must detach its listener before AuthProvider is disposed.
    _catchesProvider.dispose();
    _authProvider.dispose();
    super.dispose();
  }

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
              },
            ),
    );
  }
}