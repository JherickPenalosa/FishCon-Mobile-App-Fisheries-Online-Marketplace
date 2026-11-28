import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import '../providers/auth_provider.dart';
import '../providers/catches_provider.dart';
import '../widgets/catches/catch_card.dart';

/// Shows only the current fisherman's catch listings, newest first.
///
/// Sold-out and unavailable listings remain part of the owner's records.
/// Shared providers are owned by the app, not by this screen.
class MyRecordsScreen extends StatefulWidget {
  const MyRecordsScreen({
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
  State<MyRecordsScreen> createState() => _MyRecordsScreenState();
}

class _MyRecordsScreenState extends State<MyRecordsScreen> {
  final _searchController = TextEditingController();
  CatchAvailability? _status;

  bool get _hasFilters =>
      _status != null || _searchController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static String _normalize(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  void _resetFilters() {
    setState(() {
      _status = null;
      _searchController.clear();
    });
  }

  Widget _filters(List<CatchListing> records) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Search your catches',
            hintText: 'Fish name or pickup location',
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
              label: Text('All (${records.length})'),
              selected: _status == null,
              onSelected: (_) => setState(() => _status = null),
            ),
            for (final status in CatchAvailability.values)
              ChoiceChip(
                label: Text(
                  '${status.label} '
                  '(${records.where((entry) => entry.availability == status).length})',
                ),
                selected: _status == status,
                onSelected: (_) => setState(() => _status = status),
              ),
            if (_hasFilters)
              TextButton(
                onPressed: _resetFilters,
                child: const Text('Reset filters'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _emptyState({required bool hasRecords}) {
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
            hasRecords ? 'No matching catches' : 'No catches posted yet',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hasRecords
                ? 'Try another search or reset the availability filter.'
                : 'Your catch listings will appear here after you post them.',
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
              onPressed: _resetFilters,
              child: const Text('Reset filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cards(List<CatchListing> listings) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final minimumWidth = 300.0 * (textScale < 1 ? 1 : textScale);
        final width = constraints.maxWidth;
        final columns = width >= minimumWidth * 3 + gap * 2
            ? 3
            : width >= minimumWidth * 2 + gap
                ? 2
                : 1;
        final cardWidth = (width - gap * (columns - 1)) / columns;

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
                  isOwnListing: true,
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
        if (user == null || !user.isFisherman) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Log in with a fisherman account to view My Records.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final records = widget.catchesProvider.myRecords;
        final query = _normalize(_searchController.text);
        final results = records.where((listing) {
          if (_status != null && listing.availability != _status) return false;
          return query.isEmpty ||
              _normalize('${listing.fishName} ${listing.pickupLocation}')
                  .contains(query);
        }).toList();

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
                        'Your catches, in one place.',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Review your available, sold-out, and paused listings. '
                        'Paused listings are marked Unavailable.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      if (widget.onPostCatch != null) ...[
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
                      _filters(records),
                      const SizedBox(height: 20),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Showing ${results.length} of ${records.length} '
                          'listings · Newest first',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (results.isEmpty)
                        _emptyState(hasRecords: records.isNotEmpty)
                      else
                        _cards(results),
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