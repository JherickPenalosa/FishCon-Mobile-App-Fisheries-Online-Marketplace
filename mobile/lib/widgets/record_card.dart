import 'package:flutter/material.dart';

import '../models/catch_listing.dart';
import '../constants/app_colors.dart';
import 'workspace_columns.dart';
import 'catch_photo.dart';
import 'action_surface.dart';

String formatCatchNumber(double value) {
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

class RecordCard extends StatelessWidget {
  const RecordCard({super.key, required this.listing, required this.onTap});
  final CatchListing listing;
  final VoidCallback onTap;
  String _postedDate(DateTime value) {
    final date = value.toLocal();

    return '${date.day}/${date.month}/${date.year}';
  }

  Color _statusColor(BuildContext context, CatchAvailability availability) {
    return switch (availability) {
      CatchAvailability.available => context.fishColors.success,
      CatchAvailability.fullyReserved => context.fishColors.warning,
      CatchAvailability.soldOut => context.fishColors.textSecondary,
      CatchAvailability.unavailable => context.fishColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ActionSurface(
        radius: 14,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (listing.photoPaths.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: WorkspaceColumns.desktop(context) ? 104 : 76,
                    height: WorkspaceColumns.desktop(context) ? 110 : 90,
                    child: CatchPhoto(
                      path: listing.photoPaths.first,
                      semanticLabel: listing.fishName,
                    ),
                  ),
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: context.fishColors.selectedBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.set_meal_outlined,
                    color: context.fishColors.primary,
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
                      '₱${formatCatchNumber(listing.pricePerKg)}/kg',
                      style: TextStyle(
                        color: context.fishColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${formatCatchNumber(listing.availableQuantityKg)} '
                      'kg ${listing.isUnavailable ? 'remaining' : 'available'}',
                      style: TextStyle(
                        color: context.fishColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      listing.availability.label,
                      style: TextStyle(
                        color: _statusColor(context, listing.availability),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Posted ${_postedDate(listing.postedAt)}',
                      style: TextStyle(
                        color: context.fishColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Icon(
                  Icons.chevron_right,
                  color: context.fishColors.textSecondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
