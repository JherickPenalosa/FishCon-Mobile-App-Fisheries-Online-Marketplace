import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';

class CatchDetailsScreen extends StatelessWidget {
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

  final Widget Function(BuildContext context, String path)?
      photoBuilder;

  String _number(double value) {
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateTime(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '${local.day}/${local.month}/${local.year}'
        ' · $hour:$minute $period';
  }

  Widget _section({
    required String title,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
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
      if (onEdit != null) {
        addAction(
          ElevatedButton(
            onPressed: () => onEdit!(listing),
            child: const Text('Edit Listing'),
          ),
        );
      }

      if (onManageOrders != null) {
        addAction(
          OutlinedButton(
            onPressed: () => onManageOrders!(listing),
            child: const Text('Manage Orders'),
          ),
        );
      }
    } else {
      if (isBuyer && onOrder != null) {
        addAction(
          ElevatedButton(
            onPressed: listing.canOrder
                ? () => onOrder!(listing)
                : null,
            child: Text(
              listing.canOrder
                  ? 'Order Now'
                  : listing.availability.label,
            ),
          ),
        );
      }

      if (onMessage != null) {
        addAction(
          OutlinedButton(
            onPressed: () => onMessage!(listing),
            child: const Text('Message Fisherman'),
          ),
        );
      }
    }

    if (onViewQuestions != null) {
      addAction(
        TextButton(
          onPressed: () => onViewQuestions!(listing),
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

    final listing = context
        .watch<CatchesProvider>()
        .listingById(listingId);

    final appBar = FishConAppBar(
      title: 'Catch Details',
      showBackButton: true,
      onSettingsPressed: () {
        AccountShell.openSettings(context);
      },
      onNotificationsPressed: () {
        AccountShell.openNotifications(context);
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

    final fisherman = resolveFisherman(listing.fishermanId);
    final isOwner = user.id == listing.fishermanId;

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 28),
              children: [
                _CatchGallery(
                  // Reset the gallery when its photo selection changes.
                  key: ValueKey(
                    Object.hashAll([
                      listing.id,
                      ...listing.photoPaths,
                    ]),
                  ),
                  fishName: listing.fishName,
                  photoPaths: listing.photoPaths,
                  photoBuilder: photoBuilder,
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isOwner) ...[
                        const Text(
                          'Your catch',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        listing.fishName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '₱${_number(listing.pricePerKg)}/kg',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${_number(listing.availableQuantityKg)} '
                        'kg available · ${listing.availability.label}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${listing.arrivalStatus.label}\n'
                        '${_dateTime(listing.arrivalAt)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      _section(
                        title: 'Fisherman',
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  AppColors.selectedBackground,
                              foregroundColor: AppColors.primary,
                              child: Text(
                                fisherman?.initials ?? '?',
                              ),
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
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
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
                          style: const TextStyle(
                            color: AppColors.textSecondary,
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
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Posted ${_dateTime(listing.postedAt)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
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

  final Widget Function(BuildContext context, String path)?
      photoBuilder;

  @override
  State<_CatchGallery> createState() => _CatchGalleryState();
}

class _CatchGalleryState extends State<_CatchGallery> {
  int _photoIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.photoPaths.isEmpty) {
      return const SizedBox(
        height: 240,
        child: ColoredBox(
          color: AppColors.surfaceElevated,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.set_meal_outlined,
                  size: 64,
                  color: AppColors.textMuted,
                ),
                SizedBox(height: 12),
                Text(
                  'No catch photo',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 240,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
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
                semanticLabel:
                    '${widget.fishName} photo ${index + 1}',
              );
            },
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.headerEnd,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${_photoIndex + 1} / ${widget.photoPaths.length}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}