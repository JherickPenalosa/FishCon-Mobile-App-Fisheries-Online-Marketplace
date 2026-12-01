import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_reservation.dart';
import '../providers/auth_provider.dart';
import '../providers/reservations_provider.dart';
import '../widgets/reservations/reservation_card.dart';

/// Shared buyer orders and fisherman order requests within the workspace.
/// The provider supplies authorized records; this screen only filters them.
class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({
    super.key,
    required this.authProvider,
    required this.reservationsProvider,
    required this.onReservationSelected,
  });

  final AuthProvider authProvider;
  final ReservationsProvider reservationsProvider;
  final ValueChanged<String> onReservationSelected;

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final _searchController = TextEditingController();
  ReservationStatus? _selectedStatus;

  bool get _hasFilters =>
      _selectedStatus != null || _searchController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  void _resetFilters() {
    setState(() {
      _selectedStatus = null;
      _searchController.clear();
    });
  }

  int _count(List<CatchReservation> records, ReservationStatus status) =>
      records.where((record) => record.status == status).length;

  List<CatchReservation> _filteredRecords(
    List<CatchReservation> records,
    bool isFisherman,
  ) {
    final query = _normalize(_searchController.text);
    return records.where((record) {
      if (_selectedStatus != null && record.status != _selectedStatus) {
        return false;
      }
      if (query.isEmpty) return true;
      final participant = isFisherman ? record.buyerName : record.fishermanName;
      final searchable = _normalize([
        record.id,
        record.fishName,
        participant,
        record.pickupLocation,
      ].join(' '));
      return searchable.contains(query);
    }).toList(growable: false);
  }

  Widget _summaryTile(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(List<CatchReservation> records) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final minWidth = 145.0 * (scale < 1 ? 1 : scale);
        final columns = constraints.maxWidth >= 3 * minWidth + 2 * gap ? 3 : 1;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: width,
              child: _summaryTile('Total reservations', records.length, AppColors.primary),
            ),
            SizedBox(
              width: width,
              child: _summaryTile(
                'Pending',
                _count(records, ReservationStatus.pending),
                AppColors.warning,
              ),
            ),
            SizedBox(
              width: width,
              child: _summaryTile(
                'Confirmed',
                _count(records, ReservationStatus.confirmed),
                AppColors.success,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _filters(List<CatchReservation> records, bool isFisherman) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Search reservations',
            hintText: isFisherman
                ? 'Fish name, reservation ID or buyer'
                : 'Fish name, reservation ID or fisherman',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () => setState(() => _searchController.clear()),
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
              selected: _selectedStatus == null,
              onSelected: (_) => setState(() => _selectedStatus = null),
            ),
            for (final status in ReservationStatus.values)
              ChoiceChip(
                label: Text('${status.label} (${_count(records, status)})'),
                selected: _selectedStatus == status,
                onSelected: (_) => setState(() => _selectedStatus = status),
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

  Widget _emptyState({required bool hasRecords, required bool isFisherman}) {
    final heading = hasRecords
        ? 'No matching reservations'
        : isFisherman
            ? 'No order requests yet'
            : 'No orders yet';
    final message = hasRecords
        ? 'Try another search or reset the status filter.'
        : isFisherman
            ? 'Reservation requests for your catches will appear here.'
            : 'Visit Marketplace to request a reservation for an available catch.';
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
          const Icon(Icons.receipt_long_outlined, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          if (_hasFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _resetFilters, child: const Text('Reset filters')),
          ],
        ],
      ),
    );
  }

  Widget _cards(List<CatchReservation> records, bool isFisherman) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final minWidth = 320.0 * (scale < 1 ? 1 : scale);
        final width = constraints.maxWidth;
        final columns = width >= 3 * minWidth + 2 * gap
            ? 3
            : width >= 2 * minWidth + gap
                ? 2
                : 1;
        final cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final record in records)
              SizedBox(
                key: ValueKey(record.id),
                width: cardWidth,
                child: ReservationCard(
                  reservation: record,
                  isFisherman: isFisherman,
                  onViewDetails: () => widget.onReservationSelected(record.id),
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
        widget.reservationsProvider,
      ]),
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        if (user == null || (!user.isBuyer && !user.isFisherman)) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Log in to view your reservations.', textAlign: TextAlign.center),
            ),
          );
        }
        final isFisherman = user.isFisherman;
        final records = isFisherman
            ? widget.reservationsProvider.orderRequests
            : widget.reservationsProvider.myOrders;
        final results = _filteredRecords(records, isFisherman);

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
                      Text(
                        isFisherman ? 'Order Requests' : 'My Orders',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isFisherman
                            ? 'Review reservation requests and track orders for your catches.'
                            : 'Track your reservation requests and confirmed orders.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _summary(records),
                      const SizedBox(height: 24),
                      _filters(records, isFisherman),
                      const SizedBox(height: 20),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Showing ${results.length} of ${records.length} reservations · Newest first',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (results.isEmpty)
                        _emptyState(hasRecords: records.isNotEmpty, isFisherman: isFisherman)
                      else
                        _cards(results, isFisherman),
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
