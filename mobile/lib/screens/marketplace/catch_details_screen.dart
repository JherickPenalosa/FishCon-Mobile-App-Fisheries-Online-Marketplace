import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';

enum _ListingAction { toggleAvailability, delete }

class CatchDetailsScreen extends StatefulWidget {
  const CatchDetailsScreen({
    super.key,
    required this.listingId,
    required this.resolveFisherman,
    this.onOrder,
    this.onMessage,
    this.onEdit,
    this.onManageOrders,
    this.onViewQuestions,
    this.photoBuilder,
  });

  final String listingId;
  final AppUser? Function(String fishermanId) resolveFisherman;

  final ValueChanged<CatchListing>? onOrder;
  final ValueChanged<CatchListing>? onMessage;
  final ValueChanged<CatchListing>? onEdit;
  final ValueChanged<CatchListing>? onManageOrders;
  final ValueChanged<CatchListing>? onViewQuestions;

  final Widget Function(BuildContext context, String path)? photoBuilder;

  @override
  State<CatchDetailsScreen> createState() => _CatchDetailsScreenState();
}

class _CatchDetailsScreenState extends State<CatchDetailsScreen> {
  bool _busy = false;

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    final time = TimeOfDay.fromDateTime(local).format(context);

    return '${local.day}/${local.month}/${local.year} · $time';
  }

  void _feedback(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  bool _hasProtectedRecords(CatchListing listing) {
    return context.read<OrdersProvider>().hasOrdersForListing(listing.id) ||
        listing.reservedQuantityKg > 0 ||
        listing.soldQuantityKg > 0;
  }

  Future<void> _manageListing(
    CatchListing listing,
    _ListingAction action,
  ) async {
    if (_busy) {
      return;
    }

    final owner = context.read<AuthProvider>().currentUser;

    if (owner == null ||
        !owner.isFisherman ||
        owner.id != listing.fishermanId) {
      return;
    }

    final deleting = action == _ListingAction.delete;
    final targetUnavailable = !listing.isUnavailable;

    if (deleting && _hasProtectedRecords(listing)) {
      _feedback(
        'Listings with order records, reserved stock, or sold stock '
        'must be kept. You can mark this listing unavailable instead.',
      );
      return;
    }

    final title = deleting
        ? 'Delete this listing?'
        : targetUnavailable
        ? 'Mark this listing unavailable?'
        : 'Restore this listing?';

    final message = deleting
        ? 'This removes the catch from the marketplace and '
              'My Records. Its public thread will no longer be accessible.'
        : targetUnavailable
        ? 'The listing will be hidden from the marketplace and '
              'stop accepting new orders and comments. '
              'Existing orders and reservations will remain.'
        : 'The listing will appear in the marketplace again. '
              'Its remaining quantity determines whether buyers '
              'can place new orders.';

    final buttonLabel = deleting
        ? 'Delete Listing'
        : targetUnavailable
        ? 'Mark Unavailable'
        : 'Restore Listing';

    setState(() {
      _busy = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(buttonLabel),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) {
        return;
      }

      final currentOwner = context.read<AuthProvider>().currentUser;

      if (currentOwner == null || currentOwner.id != owner.id) {
        return;
      }

      final provider = context.read<CatchesProvider>();
      final current = provider.listingById(listing.id);

      if (current == null) {
        _feedback('This catch listing is no longer available.');
        return;
      }

      // Recheck after confirmation in case linked records changed.
      if (deleting && _hasProtectedRecords(current)) {
        _feedback(
          'This listing now has transaction records or committed stock. '
          'Mark it unavailable instead.',
        );
        return;
      }

      final error = deleting
          ? provider.deleteCatch(owner: currentOwner, listingId: current.id)
          : provider.setUnavailable(
              owner: currentOwner,
              listingId: current.id,
              isUnavailable: targetUnavailable,
            );

      if (error != null) {
        _feedback(error);
        return;
      }

      _feedback(
        deleting
            ? 'Catch listing deleted'
            : targetUnavailable
            ? 'Catch marked unavailable'
            : 'Catch listing restored',
      );

      if (deleting) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Widget _section({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                switch (title) {
                  'Fisherman' => Icons.person_outline,
                  'Pickup / Landing Location' => Icons.anchor_outlined,
                  _ => Icons.notes_outlined,
                },
                size: 20,
                color: context.fishColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _actions({
    required CatchListing listing,
    required bool isOwner,
    required bool isBuyer,
  }) {
    final actions = <Widget>[];

    void addAction(Widget button) {
      if (actions.isNotEmpty) {
        actions.add(const SizedBox(height: 12));
      }

      actions.add(button);
    }

    if (isOwner) {
      if (widget.onEdit != null) {
        addAction(
          ElevatedButton(
            onPressed: _busy ? null : () => widget.onEdit!(listing),
            child: const Text('Edit Listing'),
          ),
        );
      }

      if (widget.onManageOrders != null) {
        addAction(
          OutlinedButton(
            onPressed: _busy ? null : () => widget.onManageOrders!(listing),
            child: const Text('Manage Orders'),
          ),
        );
      }
    } else {
      if (isBuyer && widget.onOrder != null) {
        addAction(
          ElevatedButton(
            onPressed: !_busy && listing.canOrder
                ? () => widget.onOrder!(listing)
                : null,
            child: Text(
              listing.canOrder ? 'Order Now' : listing.availability.label,
            ),
          ),
        );
      }

      if (widget.onMessage != null) {
        addAction(
          OutlinedButton(
            onPressed: _busy ? null : () => widget.onMessage!(listing),
            child: const Text('Message Fisherman'),
          ),
        );
      }
    }

    if (widget.onViewQuestions != null) {
      addAction(
        TextButton(
          onPressed: _busy ? null : () => widget.onViewQuestions!(listing),
          child: const Text('Questions and Replies'),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: actions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final listing = context.watch<CatchesProvider>().listingById(
      widget.listingId,
    );

    final appBar = FishConAppBar(
      title: 'Catch Details',
      showBackButton: true,
      onBackPressed: () {
        if (!_busy) {
          Navigator.of(context).maybePop();
        }
      },
      onSettingsPressed: () {
        if (!_busy) {
          AccountShell.openSettings(context);
        }
      },
      onNotificationsPressed: () {
        if (!_busy) {
          AccountShell.openNotifications(context);
        }
      },
    );

    if (listing == null) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This catch listing is no longer available.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final fisherman = widget.resolveFisherman(listing.fishermanId);
    final isOwner = user.isFisherman && user.id == listing.fishermanId;

    final desktop = WorkspaceColumns.desktop(context);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: appBar,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: desktop ? 1180 : 700),
              child: ListView(
                padding: EdgeInsets.all(desktop ? 24 : 16),
                children: [
                  WorkspaceColumns(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: _CatchGallery(
                          key: ValueKey(
                            Object.hashAll([listing.id, ...listing.photoPaths]),
                          ),
                          fishName: listing.fishName,
                          photoPaths: listing.photoPaths,
                          photoBuilder: widget.photoBuilder,
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: desktop ? 0 : 14),
                        padding: EdgeInsets.all(desktop ? 20 : 16),
                        decoration: BoxDecoration(
                          color: context.fishColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: context.fishColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isOwner) ...[
                              Text(
                                'Your catch',
                                style: TextStyle(
                                  color: context.fishColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    listing.fishName,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (isOwner)
                                  PopupMenuButton<_ListingAction>(
                                    tooltip: 'Listing options',
                                    enabled: !_busy,
                                    onSelected: (action) {
                                      _manageListing(listing, action);
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value:
                                            _ListingAction.toggleAvailability,
                                        child: Text(
                                          listing.isUnavailable
                                              ? 'Restore Listing'
                                              : 'Mark Unavailable',
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: _ListingAction.delete,
                                        child: Text('Delete Listing'),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '₱${_number(listing.pricePerKg)}/kg',
                              style: TextStyle(
                                color: context.fishColors.primary,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${_number(listing.availableQuantityKg)} '
                              'kg available · ${listing.availability.label}',
                              style: TextStyle(
                                color: context.fishColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                            if (isOwner && listing.isUnavailable) ...[
                              const SizedBox(height: 12),
                              Text(
                                'This listing is hidden from the marketplace. '
                                'Use Listing options to restore it.',
                                style: TextStyle(
                                  color: context.fishColors.warning,
                                  height: 1.5,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.fishColors.selectedBackground,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.schedule_outlined,
                                    color: context.fishColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${listing.arrivalStatus.label}\n'
                                      '${_dateTime(listing.arrivalAt)}',
                                      style: TextStyle(
                                        color: context.fishColors.textPrimary,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _section(
                              title: 'Fisherman',
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor:
                                        context.fishColors.selectedBackground,
                                    foregroundColor: context.fishColors.primary,
                                    child: Text(fisherman?.initials ?? '?'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fisherman?.fullName ??
                                              'Profile unavailable',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (fisherman != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            fisherman.locationLabel,
                                            style: TextStyle(
                                              color: context
                                                  .fishColors
                                                  .textSecondary,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _section(
                              title: 'Pickup / Landing Location',
                              child: Text(
                                '${listing.pickupLocation}\n'
                                '${listing.locationLabel}',
                                style: TextStyle(
                                  color: context.fishColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            _section(
                              title: 'Description / Notes',
                              child: Text(
                                listing.notes.trim().isEmpty
                                    ? 'No additional notes provided.'
                                    : listing.notes,
                                style: TextStyle(
                                  color: context.fishColors.textSecondary,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Posted ${_dateTime(listing.postedAt)}',
                              style: TextStyle(
                                color: context.fishColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            _actions(
                              listing: listing,
                              isOwner: isOwner,
                              isBuyer: user.isBuyer,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatchGallery extends StatefulWidget {
  const _CatchGallery({
    super.key,
    required this.fishName,
    required this.photoPaths,
    this.photoBuilder,
  });

  final String fishName;
  final List<String> photoPaths;

  final Widget Function(BuildContext context, String path)? photoBuilder;

  @override
  State<_CatchGallery> createState() => _CatchGalleryState();
}

class _CatchGalleryState extends State<_CatchGallery> {
  int _photoIndex = 0;
  final _controller = PageController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _step(int delta) {
    final target = (_photoIndex + delta) % widget.photoPaths.length;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(target);
      return;
    }
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.photoPaths.isEmpty) {
      return SizedBox(
        height: 240,
        child: ColoredBox(
          color: context.fishColors.surfaceElevated,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.set_meal_outlined,
                  size: 64,
                  color: context.fishColors.textMuted,
                ),
                SizedBox(height: 12),
                Text(
                  'No catch photo',
                  style: TextStyle(color: context.fishColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: WorkspaceColumns.desktop(context) ? 400 : 240,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.photoPaths.length,
            onPageChanged: (index) {
              setState(() {
                _photoIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final path = widget.photoPaths[index];

              if (widget.photoBuilder != null) {
                return widget.photoBuilder!(context, path);
              }

              return CatchPhoto(
                path: path,
                semanticLabel: '${widget.fishName} photo ${index + 1}',
              );
            },
          ),
          if (widget.photoPaths.length > 1 && WorkspaceColumns.desktop(context))
            for (final delta in [-1, 1])
              Align(
                alignment: delta < 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: IconButton.filled(
                    tooltip: delta < 0 ? 'Previous photo' : 'Next photo',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _step(delta),
                    icon: Icon(
                      delta < 0 ? Icons.chevron_left : Icons.chevron_right,
                    ),
                  ),
                ),
              ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.headerEnd,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${_photoIndex + 1} / ${widget.photoPaths.length}',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
