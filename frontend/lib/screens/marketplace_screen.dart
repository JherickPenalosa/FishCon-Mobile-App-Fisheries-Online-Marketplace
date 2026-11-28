import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import '../providers/auth_provider.dart';
import '../providers/catches_provider.dart';
import '../widgets/catches/catch_card.dart';

/// Marketplace content displayed inside the authenticated workspace.
///
/// Receives the shared providers; it never creates or disposes them.
/// Navigation and posting are handled by the parent callbacks.
class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({
    super.key,
    required this.authProvider,
    required this.catchesProvider,
    required this.onCatchSelected,
    this.onPostCatch,
  });

  final AuthProvider authProvider;
  final CatchesProvider catchesProvider;
  final ValueChanged<String> onCatchSelected;
  final VoidCallback? onPostCatch;

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchController = TextEditingController();
  CatchArrivalStatus? _arrivalStatus;
  bool _localOnly = false;

  bool get _hasFilters =>
      _searchController.text.trim().isNotEmpty ||
      _arrivalStatus != null ||
      _localOnly;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _arrivalStatus = null;
      _localOnly = false;
    });
  }

  Widget _filters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Search catches',
            hintText: 'Fish name, fisherman, or location',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      setState(() => _searchController.clear());
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('All arrivals'),
              selected: _arrivalStatus == null,
              onSelected: (_) => setState(() => _arrivalStatus = null),
            ),
            ChoiceChip(
              label: const Text('Arrived'),
              selected: _arrivalStatus == CatchArrivalStatus.arrived,
              onSelected: (_) => setState(
                () => _arrivalStatus = CatchArrivalStatus.arrived,
              ),
            ),
            ChoiceChip(
              label: const Text('Expected arrival'),
              selected: _arrivalStatus == CatchArrivalStatus.expected,
              onSelected: (_) => setState(
                () => _arrivalStatus = CatchArrivalStatus.expected,
              ),
            ),
            FilterChip(
              label: const Text('My barangay'),
              selected: _localOnly,
              onSelected: (selected) => setState(() => _localOnly = selected),
            ),
            if (_hasFilters)
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Reset filters'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _hasFilters
                ? 'No catches match your search'
                : 'No catches available yet',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _hasFilters
                ? 'Try another fish name or reset your filters to see '
                    'all available catches.'
                : 'New catches from fishermen will appear here '
                    'when they become available.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          if (_hasFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _clearFilters,
              child: const Text('Reset filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _catchList(List<CatchListing> listings, String userId) {
    if (listings.isEmpty) return _emptyState();

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final minimumCardWidth = 300.0 * (textScale < 1 ? 1 : textScale);
        final width = constraints.maxWidth;
        final columns = width >= minimumCardWidth * 3 + gap * 2
            ? 3
            : width >= minimumCardWidth * 2 + gap
                ? 2
                : 1;
        final cardWidth = (width - gap * (columns - 1)) / columns;

        // Natural card heights allow long names and larger text to wrap.
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final listing in listings)
              SizedBox(
                key: ValueKey(listing.id),
                width: cardWidth,
                child: CatchCard(
                  listing: listing,
                  isOwnListing: listing.belongsTo(userId),
                  onViewDetails: () => widget.onCatchSelected(listing.id),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.authProvider,
        widget.catchesProvider,
      ]),
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        if (user == null) {
          return const Center(child: Text('Log in to view the marketplace.'));
        }

        final listings = widget.catchesProvider.marketplaceListings(
          search: _searchController.text,
          arrivalStatus: _arrivalStatus,
          city: _localOnly ? user.city : null,
          barangay: _localOnly ? user.barangay : null,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 20.0 : 32.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Find your next fresh catch.',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Browse available catches from local fishermen. '
                        'Open a listing to check its details.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      if (user.isFisherman && widget.onPostCatch != null) ...[
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton(
                            onPressed: widget.onPostCatch,
                            child: const Text('Post a catch'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      _filters(),
                      const SizedBox(height: 20),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          '${listings.length} '
                          '${listings.length == 1 ? 'catch' : 'catches'} '
                          '${_localOnly ? 'in ${user.location}' : 'available'}'
                          ' · Newest first',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _catchList(listings, user.id),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}