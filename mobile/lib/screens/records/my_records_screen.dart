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

  String _number(double value) {
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _postedDate(DateTime value) {
    final date = value.toLocal();

    return '${date.day}/${date.month}/${date.year}';
  }

  Color _statusColor(CatchAvailability availability) {
    return switch (availability) {
      CatchAvailability.available => AppColors.success,
      CatchAvailability.fullyReserved => AppColors.warning,
      CatchAvailability.soldOut => AppColors.textSecondary,
      CatchAvailability.unavailable => AppColors.error,
    };
  }

  Widget _recordCard(CatchListing listing) {
    return Padding(
      key: ValueKey(listing.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(
            color: AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => widget.onCatchSelected(listing),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.selectedBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.set_meal_outlined,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.fishName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₱${_number(listing.pricePerKg)}/kg',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${_number(listing.availableQuantityKg)} '
                        'kg available',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        listing.availability.label,
                        style: TextStyle(
                          color: _statusColor(listing.availability),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Posted ${_postedDate(listing.postedAt)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Text(
            'No catch posts yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Choose Add New Catch to publish your first listing.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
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
        body: Center(
          child: Text('Catch records are for fisherman accounts.'),
        ),
      );
    }

    final records = context
        .watch<CatchesProvider>()
        .listingsFor(user.id);

    final visibleRecords = _showAll
        ? records
        : records.take(3).toList();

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
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'My Records',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Maayong adlaw, ${user.firstName}!',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Ready to sell your catch?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Add the fish details, price, and pickup '
                        'location to publish a listing.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: widget.onAddCatch,
                        child: const Text('Add New Catch'),
                      ),
                    ],
                  ),
                ),
                if (widget.onOrderRequestsPressed != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: widget.onOrderRequestsPressed,
                    child: const Text('Order Requests'),
                  ),
                ],
                const SizedBox(height: 28),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(
                      _showAll ? 'All Catch Posts' : 'Recent Records',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (records.length > 3)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _showAll = !_showAll;
                          });
                        },
                        child: Text(
                          _showAll ? 'Show Recent' : 'View All',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${records.length} '
                  '${records.length == 1 ? 'catch post' : 'catch posts'}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                if (records.isEmpty)
                  _emptyState()
                else
                  for (final listing in visibleRecords)
                    _recordCard(listing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}