import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/catch_card.dart';
import '../../widgets/fishcon_app_bar.dart';
import '../../widgets/marketplace_carousel.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({
    super.key,
    required this.onCatchSelected,
    this.onMessagesPressed,
  });

  final ValueChanged<CatchListing> onCatchSelected;
  final VoidCallback? onMessagesPressed;

  @override
  State<MarketplaceScreen> createState() =>
      _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchController = TextEditingController();

  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _query = '';
    });
  }

  Widget _emptyState({
    required bool hasSearch,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 40,
      ),
      child: Column(
        children: [
          Text(
            hasSearch ? 'No matching catches' : 'No catches available',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hasSearch
                ? 'Try another fish name or change your location.'
                : 'Check another location or come back for new listings.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          if (hasSearch)
            TextButton(
              onPressed: _clearSearch,
              child: const Text('Clear Search'),
            ),
          TextButton(
            onPressed: () {
              AccountShell.openSettings(context);
            },
            child: const Text('Change Location'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final settings = context
        .watch<SettingsProvider>()
        .settingsFor(user.id);

    final listings = context
        .watch<CatchesProvider>()
        .marketplaceListings(
          query: _query,
          location: settings.marketplaceLocation,
        );

    final locationLabel = settings.marketplaceLocation.isEmpty
        ? 'All locations'
        : settings.marketplaceLocation;

    return Scaffold(
      appBar: FishConAppBar(
        onSettingsPressed: () {
          AccountShell.openSettings(context);
        },
        onNotificationsPressed: () {
          AccountShell.openNotifications(context);
        },
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = constraints.maxWidth - 40;

                final largeText =
                    MediaQuery.textScalerOf(context).scale(14) > 19;

                final int columns;

                if (contentWidth < 300 || largeText) {
                  columns = 1;
                } else if (contentWidth >= 700) {
                  columns = 3;
                } else {
                  columns = 2;
                }

                const spacing = 12.0;

                final cardWidth =
                    (contentWidth - spacing * (columns - 1)) / columns;

                return ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Marketplace',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (widget.onMessagesPressed != null)
                          IconButton(
                            tooltip: 'Messages',
                            onPressed: widget.onMessagesPressed,
                            icon: const Icon(Icons.mail_outline),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Browse catch listings from local fishermen.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const MarketplaceCarousel(),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: (value) {
                        setState(() {
                          _query = value;
                        });
                      },
                      onSubmitted: (_) {
                        FocusScope.of(context).unfocus();
                      },
                      decoration: InputDecoration(
                        hintText: 'Search fish name',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          AccountShell.openSettings(context);
                        },
                        child: Text(
                          'Location: $locationLabel · Change',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${listings.length} '
                      '${listings.length == 1 ? 'listing' : 'listings'}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (listings.isEmpty)
                      _emptyState(
                        hasSearch: _query.trim().isNotEmpty,
                      )
                    else
                      Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final listing in listings)
                            SizedBox(
                              width: cardWidth,
                              child: CatchCard(
                                listing: listing,
                                isOwnCatch:
                                    listing.fishermanId == user.id,
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                  widget.onCatchSelected(listing);
                                },
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}