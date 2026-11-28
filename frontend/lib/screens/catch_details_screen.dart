import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import '../providers/auth_provider.dart';
import '../providers/catches_provider.dart';

/// Catch details displayed inside the authenticated workspace.
///
/// Optional actions appear only when the parent supplies their callbacks.
/// Reservation and editing flows must also validate the account and stock.
class CatchDetailsScreen extends StatelessWidget {
  const CatchDetailsScreen({
    super.key,
    required this.listingId,
    required this.authProvider,
    required this.catchesProvider,
    required this.onBack,
    this.onRequestReservation,
    this.onMessageFisherman,
    this.onEditCatch,
  });

  final String listingId;
  final AuthProvider authProvider;
  final CatchesProvider catchesProvider;
  final VoidCallback onBack;

  /// Receives the catch ID.
  final ValueChanged<String>? onRequestReservation;

  /// Receives the fisherman's account ID.
  final ValueChanged<String>? onMessageFisherman;

  /// Receives the owner's catch ID.
  final ValueChanged<String>? onEditCatch;

  static String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateTime(BuildContext context, DateTime value) {
    final local = value.toLocal();
    final labels = MaterialLocalizations.of(context);
    final date = labels.formatMediumDate(local);
    final time = labels.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '$date at $time';
  }

  Widget _field(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _information(BuildContext context, CatchListing listing) {
    final user = authProvider.currentUser!;
    final owner = authProvider.userById(listing.fishermanId);
    final isOwner = user.isFisherman && listing.belongsTo(user.id);
    final isBuyer = user.isBuyer && !listing.belongsTo(user.id);
    final statusColor = switch (listing.availability) {
      CatchAvailability.available => AppColors.success,
      CatchAvailability.soldOut => AppColors.textSecondary,
      CatchAvailability.unavailable => AppColors.warning,
    };
    final expected = listing.expectedArrivalAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            Text(
              listing.availability.label,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isOwner)
              const Text(
                'Your catch',
                style: TextStyle(color: AppColors.primary),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          listing.fishName,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '₱${_number(listing.pricePerKg)} / kg',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${_number(listing.availableKg)} kg remaining',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Divider(height: 1, color: AppColors.divider),
        ),
        _field('Fisherman', owner?.fullName ?? listing.fishermanName),
        _field('Community', listing.location),
        _field('Pickup location', listing.pickupLocation),
        _field(
          'Arrival',
          listing.arrivalStatus == CatchArrivalStatus.arrived
              ? 'Arrived'
              : expected == null
                  ? 'Expected arrival'
                  : 'Expected ${_dateTime(context, expected)}',
        ),
        if (listing.description.isNotEmpty)
          _field('About this catch', listing.description),
        _field('Posted', _dateTime(context, listing.createdAt)),
        if (!listing.isAvailable)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Text(
              listing.isSoldOut
                  ? 'This catch is sold out.'
                  : 'The fisherman has paused this listing.',
              style: const TextStyle(
                color: AppColors.warning,
                height: 1.5,
              ),
            ),
          ),
        if (isBuyer && listing.isAvailable && onRequestReservation != null) ...[
          FilledButton(
            onPressed: () => onRequestReservation!(listing.id),
            child: const Text('Request reservation'),
          ),
          const SizedBox(height: 10),
          const Text(
            'A request becomes confirmed when the fisherman accepts it.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (isBuyer && onMessageFisherman != null)
          OutlinedButton(
            onPressed: () => onMessageFisherman!(listing.fishermanId),
            child: const Text('Message fisherman'),
          ),
        if (isOwner && onEditCatch != null)
          FilledButton(
            onPressed: () => onEditCatch!(listing.id),
            child: const Text('Edit catch'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, catchesProvider]),
      builder: (context, child) {
        final listing = catchesProvider.listingById(listingId);
        final signedIn = authProvider.isLoggedIn;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Back to listings'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!signedIn || listing == null)
                    Text(
                      !signedIn
                          ? 'Log in to view this catch.'
                          : 'This catch is no longer available to view.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 18,
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final scale =
                            MediaQuery.textScalerOf(context).scale(16) / 16;
                        final gallery = _CatchGallery(
                          key: ValueKey((
                            listing.id,
                            Object.hashAll(listing.imagePaths),
                          )),
                          listing: listing,
                        );
                        final information = _information(context, listing);

                        if (constraints.maxWidth < 880 * scale) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              gallery,
                              const SizedBox(height: 28),
                              information,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: gallery),
                            const SizedBox(width: 36),
                            Expanded(flex: 5, child: information),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Manual gallery: swipe or use the previous/next buttons.
class _CatchGallery extends StatefulWidget {
  const _CatchGallery({super.key, required this.listing});

  final CatchListing listing;

  @override
  State<_CatchGallery> createState() => _CatchGalleryState();
}

class _CatchGalleryState extends State<_CatchGallery> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int page) {
    if (!_controller.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _fallback() {
    return const Center(
      child: Text(
        'Photo unavailable',
        style: TextStyle(color: AppColors.textMuted),
      ),
    );
  }

  Widget _image(String path, int index) {
    final label = '${widget.listing.fishName}, photo ${index + 1} '
        'of ${widget.listing.imagePaths.length}';
    final scheme = Uri.tryParse(path)?.scheme.toLowerCase();
    final isWebImage = scheme == 'http' ||
        scheme == 'https' ||
        scheme == 'blob' ||
        scheme == 'data';

    return isWebImage
        ? Image.network(
            path,
            fit: BoxFit.contain,
            semanticLabel: label,
            errorBuilder: (context, error, stackTrace) => _fallback(),
          )
        : Image.asset(
            path,
            fit: BoxFit.contain,
            semanticLabel: label,
            errorBuilder: (context, error, stackTrace) => _fallback(),
          );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.listing.imagePaths;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color: AppColors.inputBackground,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: images.isEmpty
                  ? _fallback()
                  : PageView.builder(
                      controller: _controller,
                      itemCount: images.length,
                      onPageChanged: (page) => setState(() => _index = page),
                      itemBuilder: (context, index) =>
                          _image(images[index], index),
                    ),
            ),
          ),
        ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous photo',
                onPressed: _index > 0 ? () => _select(_index - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${_index + 1} / ${images.length}',
                  semanticsLabel: 'Photo ${_index + 1} of ${images.length}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              IconButton(
                tooltip: 'Next photo',
                onPressed: _index < images.length - 1
                    ? () => _select(_index + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ],
    );
  }
}