import '../../widgets/harbor_banner.dart';
import '../../app/workspace_sidebar.dart';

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

enum _Sort {
  recent('Newest first'),
  low('Lowest price'),
  high('Highest price'),
  stock('Most stock');

  const _Sort(this.label);
  final String label;
}

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({
    super.key,
    required this.onCatchSelected,
    this.onMessagesPressed,
  });

  final ValueChanged<CatchListing> onCatchSelected;
  final VoidCallback? onMessagesPressed;

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchController = TextEditingController();

  String _query = '';
  bool _available = false, _arrived = false;
  _Sort _sort = _Sort.recent;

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

  Widget _emptyState({required bool hasSearch}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        children: [
          Text(
            hasSearch ? 'No matching catches' : 'No catches available',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            hasSearch
                ? 'Try another fish name or change your location.'
                : 'Check another location or come back for new listings.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.fishColors.textSecondary,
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

    final settings = context.watch<SettingsProvider>().settingsFor(user.id);

    final matches = context.watch<CatchesProvider>().marketplaceListings(
      query: _query,
      location: settings.marketplaceLocation,
    );

    final locationLabel = settings.marketplaceLocation.isEmpty
        ? 'All locations'
        : settings.marketplaceLocation;

    final appearance = context.watch<WorkspaceAppearance?>();
    final web = appearance != null;
    final desktop = web && MediaQuery.sizeOf(context).width >= 900;
    final listings = matches
        .where(
          (item) =>
              ((!_available || item.canOrder) &&
              (!_arrived || item.arrivalStatus == CatchArrivalStatus.arrived)),
        )
        .toList();
    if (_sort != _Sort.recent) {
      listings.sort((a, b) {
        final difference = switch (_sort) {
          _Sort.low => a.pricePerKg.compareTo(b.pricePerKg),
          _Sort.high => b.pricePerKg.compareTo(a.pricePerKg),
          _Sort.stock => b.availableQuantityKg.compareTo(a.availableQuantityKg),
          _Sort.recent => 0,
        };
        return difference == 0 ? b.postedAt.compareTo(a.postedAt) : difference;
      });
    }
    final light = context.fishColors.light;
    final search = TextField(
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
    );
    final sort = PopupMenuButton<_Sort>(
      tooltip: 'Sort catches',
      initialValue: _sort,
      onSelected: (value) => setState(() => _sort = value),
      itemBuilder: (_) => [
        for (final value in _Sort.values)
          PopupMenuItem(value: value, child: Text(value.label)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort, size: 19),
            const SizedBox(width: 8),
            Text(_sort.label),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktop)
          const Text(
            'Local catches',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        if (desktop) const SizedBox(height: 14),
        search,
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChip(
              label: const Text('Available only'),
              selected: _available,
              onSelected: (value) => setState(() => _available = value),
            ),
            FilterChip(
              label: const Text('Arrived'),
              selected: _arrived,
              onSelected: (value) => setState(() => _arrived = value),
            ),
            if (desktop) sort,
          ],
        ),
      ],
    );
    final page = Scaffold(
      backgroundColor: web ? Colors.transparent : null,
      appBar: FishConAppBar(
        title: 'Marketplace',
        onMessagesPressed: widget.onMessagesPressed,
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
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 840),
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

                final spacing = desktop ? 20.0 : 12.0;

                final cardWidth =
                    (contentWidth - spacing * (columns - 1)) / columns;

                return ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(20),
                  children: [
                    HarborBanner(
                      heading: 'Maayong adlaw, ${user.firstName}!',
                      description: desktop
                          ? 'Browse fresh catch from local fishermen and arrange pickup.'
                          : 'Find fresh catch near you.',
                      symbol: Icons.storefront_rounded,
                      actions: [
                        FilledButton.icon(
                          onPressed: () => AccountShell.openSettings(context),
                          icon: const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                          ),
                          label: Text(
                            desktop
                                ? 'Change location - $locationLabel'
                                : locationLabel,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (!desktop) ...[
                      const MarketplaceCarousel(autoplay: true),
                      const SizedBox(height: 14),
                      panel,
                    ] else if (contentWidth >= 730 && !largeText)
                      Row(
                        children: [
                          Expanded(flex: 6, child: panel),
                          const SizedBox(width: 36),
                          const Expanded(
                            flex: 4,
                            child: MarketplaceCarousel(autoplay: true),
                          ),
                        ],
                      )
                    else ...[
                      panel,
                      const SizedBox(height: 12),
                      const MarketplaceCarousel(autoplay: true),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${listings.length} '
                          '${listings.length == 1 ? 'listing' : 'listings'}',
                          style: TextStyle(
                            color: light
                                ? Colors.blueGrey.shade800
                                : context.fishColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        if (!desktop) sort,
                      ],
                    ),
                    SizedBox(height: desktop ? 16 : 6),
                    if (listings.isEmpty && (_available || _arrived))
                      Center(
                        child: TextButton.icon(
                          icon: const Icon(Icons.filter_alt_off_outlined),
                          onPressed: () => setState(() {
                            _available = false;
                            _arrived = false;
                          }),
                          label: const Text(
                            'No matching catches. Clear filters',
                          ),
                        ),
                      )
                    else if (listings.isEmpty)
                      _emptyState(hasSearch: _query.trim().isNotEmpty)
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
                                isOwnCatch: listing.fishermanId == user.id,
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
    if (!web) return page;
    return DecoratedBox(
      decoration: WorkspaceAppearance.background(light),
      child: page,
    );
  }
}
