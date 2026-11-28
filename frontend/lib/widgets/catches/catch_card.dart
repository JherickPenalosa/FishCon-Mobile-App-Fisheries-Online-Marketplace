import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';

/// A listing preview shared by Marketplace and My Records.
///
/// The parent opens catch details and decides which owner actions are allowed.
/// This widget does not change stock or create a reservation.
class CatchCard extends StatelessWidget {
  const CatchCard({
    super.key,
    required this.listing,
    required this.onViewDetails,
    this.isOwnListing = false,
  });

  final CatchListing listing;
  final VoidCallback onViewDetails;
  final bool isOwnListing;

  static String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Color get _availabilityColor => switch (listing.availability) {
        CatchAvailability.available => AppColors.success,
        CatchAvailability.soldOut => AppColors.textSecondary,
        CatchAvailability.unavailable => AppColors.warning,
      };

  String _arrivalText(BuildContext context) {
    if (listing.arrivalStatus == CatchArrivalStatus.arrived) {
      return 'Arrived';
    }

    final arrival = listing.expectedArrivalAt?.toLocal();
    if (arrival == null) {
      return 'Expected arrival';
    }

    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatMediumDate(arrival);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(arrival),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return 'Expected $date at $time';
  }

  Widget _photo() {
    final path = listing.mainImagePath;

    Widget fallback() {
      return const ColoredBox(
        color: AppColors.inputBackground,
        child: Center(
          child: Text(
            'Photo unavailable',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    Widget photo;
    if (path == null) {
      photo = fallback();
    } else {
      final scheme = Uri.tryParse(path)?.scheme.toLowerCase();
      final isWebImage = scheme == 'http' ||
          scheme == 'https' ||
          scheme == 'blob' ||
          scheme == 'data';

      photo = isWebImage
          ? Image.network(
              path,
              fit: BoxFit.cover,
              semanticLabel: '${listing.fishName} catch photo',
              errorBuilder: (context, error, stackTrace) => fallback(),
            )
          : Image.asset(
              path,
              fit: BoxFit.cover,
              semanticLabel: '${listing.fishName} catch photo',
              errorBuilder: (context, error, stackTrace) => fallback(),
            );
    }

    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Stack(
        fit: StackFit.expand,
        children: [
          photo,
          if (listing.imagePaths.length > 1)
            Positioned(
              right: 12,
              bottom: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.headerEnd,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    '${listing.imagePaths.length} photos',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _photo(),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Text(
                      listing.availability.label,
                      style: TextStyle(
                        color: _availabilityColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isOwnListing)
                      const Text(
                        'Your catch',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  listing.fishName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '₱${_number(listing.pricePerKg)} / kg',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_number(listing.availableKg)} kg remaining',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  listing.fishermanName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  listing.location,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _arrivalText(context),
                  style: TextStyle(
                    color: listing.arrivalStatus == CatchArrivalStatus.expected
                        ? AppColors.warning
                        : AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: onViewDetails,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    isOwnListing ? 'View your catch' : 'View details',
                    textAlign: TextAlign.center,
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