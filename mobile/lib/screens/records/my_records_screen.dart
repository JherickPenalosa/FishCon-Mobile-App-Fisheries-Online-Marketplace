import '../../widgets/activity_strip.dart';
import '../../widgets/harbor_banner.dart';
import '../../widgets/workspace_columns.dart';
import '../../widgets/record_card.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class MyRecordsScreen extends StatefulWidget {
  const MyRecordsScreen({
    super.key,
    required this.onAddCatch,
    required this.onCatchSelected,
    this.onOrderRequestsPressed,
  });

  final VoidCallback onAddCatch;
  final ValueChanged<CatchListing> onCatchSelected;
  final VoidCallback? onOrderRequestsPressed;

  @override
  State<MyRecordsScreen> createState() => _MyRecordsScreenState();
}

class _MyRecordsScreenState extends State<MyRecordsScreen> {
  bool _showAll = false;
  CatchAvailability? _status;

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.fishColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.fishColors.border),
      ),
      child: Column(
        children: [
          Text(
            'No catch posts yet',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 10),
          Text(
            'Choose Add New Catch to publish your first listing.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.fishColors.textSecondary,
              height: 1.5,
            ),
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

    if (!user.isFisherman) {
      return const Scaffold(
        body: Center(child: Text('Catch records are for fisherman accounts.')),
      );
    }

    final records = context.watch<CatchesProvider>().listingsFor(user.id);

    final available = records.where(
      (listing) => listing.availability == CatchAvailability.available,
    );
    final stock = available.fold<double>(
      0,
      (total, item) => total + item.availableQuantityKg,
    );
    final desktop = WorkspaceColumns.desktop(context);
    final filtered = _status != null;
    final visibleRecords = filtered
        ? records.where((item) => item.availability == _status).toList()
        : _showAll
        ? records
        : records.take(3).toList();
    String weight(double Function(CatchListing item) amount) =>
        '${formatCatchNumber(records.fold<double>(0, (total, item) => total + amount(item)))} kg';
    return Scaffold(
      appBar: FishConAppBar(
        title: 'My Records',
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
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                HarborBanner(
                  heading: 'Your catch log',
                  description:
                      '${formatCatchNumber(stock)} kg available across ${available.length} active ${available.length == 1 ? 'listing' : 'listings'}',
                  symbol: Icons.inventory_2_outlined,
                  actions: [
                    if (widget.onOrderRequestsPressed != null)
                      OutlinedButton.icon(
                        onPressed: widget.onOrderRequestsPressed,
                        icon: const Icon(Icons.receipt_long_outlined),
                        label: Text(desktop ? 'Order Requests' : 'Orders'),
                      ),
                    FilledButton.icon(
                      onPressed: widget.onAddCatch,
                      icon: const Icon(Icons.add),
                      label: Text(desktop ? 'Add New Catch' : 'Add catch'),
                    ),
                  ],
                ),
                ActivityStrip([
                  (
                    Icons.set_meal_outlined,
                    'Available',
                    '${formatCatchNumber(stock)} kg',
                  ),
                  (
                    Icons.pending_actions,
                    'Reserved',
                    weight((item) => item.reservedQuantityKg),
                  ),
                  (
                    Icons.task_alt,
                    'Sold',
                    weight((item) => item.soldQuantityKg),
                  ),
                  (
                    Icons.inventory_2_outlined,
                    'Catch posts',
                    records.length.toString(),
                  ),
                ]),
                const SizedBox(height: 16),

                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(
                      filtered
                          ? desktop
                                ? 'Filtered records'
                                : _status!.label
                          : _showAll
                          ? 'All Catch Posts'
                          : 'Recent Records',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    PopupMenuButton<CatchAvailability>(
                      tooltip: 'Filter records by status',
                      onSelected: (status) => setState(() => _status = status),
                      itemBuilder: (_) => [
                        for (final status in CatchAvailability.values)
                          PopupMenuItem(
                            value: status,
                            child: Text(status.label),
                          ),
                      ],
                      child: !desktop
                          ? SizedBox.square(
                              dimension: 44,
                              child: Icon(
                                Icons.filter_list,
                                color: context.fishColors.primary,
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.filter_list, size: 18),
                                  const SizedBox(width: 8),
                                  Text(_status?.label ?? 'All statuses'),
                                  const Icon(Icons.expand_more, size: 18),
                                ],
                              ),
                            ),
                    ),
                    if (filtered)
                      TextButton(
                        onPressed: () => setState(() => _status = null),
                        child: const Text('Clear filter'),
                      )
                    else if (records.length > 3)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _showAll = !_showAll;
                          });
                        },
                        child: Text(_showAll ? 'Show Recent' : 'View All'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (filtered && visibleRecords.isEmpty)
                  const Text(
                    'No catches with this status. Choose another status or clear the filter.',
                  )
                else if (records.isEmpty)
                  _emptyState()
                else
                  WorkspaceColumns(
                    allowThree: visibleRecords.length == 3,
                    children: [
                      for (final listing in visibleRecords)
                        RecordCard(
                          key: ValueKey(listing.id),
                          listing: listing,
                          onTap: () => widget.onCatchSelected(listing),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
