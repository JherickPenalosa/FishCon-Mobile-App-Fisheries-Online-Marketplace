import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';

/// A reusable marketplace card.
///
/// Supply photoBuilder later for photos selected from the device.
/// Without it, photo paths are treated as bundled image assets.
class CatchCard extends StatelessWidget {
  const CatchCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.isOwnCatch = false,
    this.photoBuilder,
  });

  final CatchListing listing;
  final VoidCallback onTap;
  final bool isOwnCatch;

  final Widget Function(BuildContext context, String path)?
      photoBuilder;

  String _formatNumber(double value) {
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Color get _statusColor {
    return switch (listing.availability) {
      CatchAvailability.available => AppColors.success,
      CatchAvailability.fullyReserved => AppColors.warning,
      CatchAvailability.soldOut => AppColors.textSecondary,
      CatchAvailability.unavailable => AppColors.error,
    };
  }

  Widget _photoPlaceholder() {
    return Container(
      color: AppColors.surfaceElevated,
      alignment: Alignment.center,
      child: const Icon(
        Icons.set_meal_outlined,
        size: 44,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _photo(BuildContext context) {
    if (!listing.hasPhotos) {
      return _photoPlaceholder();
    }

    final path = listing.photoPaths.first;

    if (photoBuilder != null) {
      return photoBuilder!(context, path);
    }

    return Image.asset(
      path,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _photoPlaceholder();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = listing.locationLabel;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _photo(context),
                  if (isOwnCatch)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.headerEnd,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Your catch',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.fishName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₱${_formatNumber(listing.pricePerKg)}/kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_formatNumber(listing.availableQuantityKg)} '
                    'kg available',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    location.isEmpty
                        ? listing.pickupLocation
                        : location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    listing.availability.label,
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listing.arrivalStatus.label,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}