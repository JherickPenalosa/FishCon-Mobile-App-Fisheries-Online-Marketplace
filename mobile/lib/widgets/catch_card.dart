import 'action_surface.dart';
import 'workspace_columns.dart';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import 'catch_photo.dart';

/// Marketplace card displaying a catch and its first photo.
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

  /// Optional override for custom image rendering.
  final Widget Function(BuildContext context, String path)? photoBuilder;

  String _formatNumber(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Color get _statusColor {
    return switch (listing.availability) {
      CatchAvailability.available => AppColors.success,
      CatchAvailability.fullyReserved => AppColors.warning,
      CatchAvailability.soldOut => AppColors.textSecondary,
      CatchAvailability.unavailable => AppColors.error,
    };
  }

  Widget _photo(BuildContext context) {
    final path = listing.hasPhotos ? listing.photoPaths.first : '';

    if (path.isNotEmpty && photoBuilder != null) {
      return photoBuilder!(context, path);
    }

    return CatchPhoto(
      path: path,
      semanticLabel: '${listing.fishName} catch photo',
    );
  }

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final location = listing.locationLabel;
    final desktop = WorkspaceColumns.desktop(context);
    final colors = context.fishColors;
    Widget detail(IconData icon, String value) => Row(
      children: [
        Icon(icon, size: 16, color: colors.textMuted),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        ),
      ],
    );

    return ActionSurface(
      radius: 16,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: MediaQuery.sizeOf(context).width >= 900 ? 1.85 : 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _photo(context),
                if (listing.availability != CatchAvailability.available)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xe6092033),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          listing.availability.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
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
          if (desktop)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        listing.fishName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 19,
                        ),
                      ),
                      Text(
                        '\u20b1${_formatNumber(listing.pricePerKg)}/kg',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  detail(
                    Icons.location_on_outlined,
                    location.isEmpty ? listing.pickupLocation : location,
                  ),
                  const SizedBox(height: 7),
                  detail(
                    Icons.schedule,
                    '${listing.arrivalStatus.label}  /  ${MaterialLocalizations.of(context).formatShortDate(listing.arrivalAt.toLocal())}',
                  ),
                  Divider(height: 24, color: colors.divider),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 9,
                        color: listing.canOrder
                            ? colors.success
                            : colors.textMuted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          listing.canOrder
                              ? '${_formatNumber(listing.availableQuantityKg)} kg available'
                              : listing.availability.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: listing.canOrder
                                ? colors.success
                                : colors.textMuted,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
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
                    style: TextStyle(
                      color: light
                          ? const Color(0xff006a91)
                          : AppColors.primary,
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
                    style: TextStyle(
                      color: light
                          ? Colors.blueGrey.shade800
                          : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    location.isEmpty ? listing.pickupLocation : location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: light
                          ? Colors.blueGrey.shade800
                          : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    listing.availability.label,
                    style: TextStyle(
                      color: light
                          ? Color.lerp(_statusColor, Colors.black, .55)
                          : _statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listing.arrivalStatus.label,
                    style: TextStyle(
                      color: light
                          ? Colors.blueGrey.shade700
                          : AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
