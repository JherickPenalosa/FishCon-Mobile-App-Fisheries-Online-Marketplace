import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import '../providers/auth_provider.dart';
import '../providers/catches_provider.dart';
import '../providers/reservations_provider.dart';

/// Buyer-only request form displayed inside the authenticated workspace.
class ReservationFormScreen extends StatefulWidget {
  const ReservationFormScreen({
    super.key,
    required this.listingId,
    required this.authProvider,
    required this.catchesProvider,
    required this.reservationsProvider,
    required this.onBack,
    required this.onSaved,
  });

  final String listingId;
  final AuthProvider authProvider;
  final CatchesProvider catchesProvider;
  final ReservationsProvider reservationsProvider;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime? _pickupAt;
  String? _error;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool _canRequest(CatchListing? listing) {
    final user = widget.authProvider.currentUser;
    return user != null &&
        user.isBuyer &&
        listing != null &&
        listing.isAvailable &&
        !listing.belongsTo(user.id);
  }

  double? get _quantity => double.tryParse(_quantityController.text.trim());

  String _kg(double value) =>
      value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

  String _money(double value) => '₱${value.toStringAsFixed(2)}';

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

  String? _validateQuantity(CatchListing listing) {
    final quantity = _quantity;
    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return 'Enter a valid quantity greater than zero.';
    }
    final scaled = quantity * 100;
    if (!scaled.isFinite ||
        scaled.roundToDouble() < 1 ||
        (scaled - scaled.roundToDouble()).abs() > 0.000001) {
      return 'Use up to two decimal places.';
    }
    if (scaled.roundToDouble() / 100 - listing.availableKg > 0.000000001) {
      return 'Requested quantity exceeds available stock.';
    }
    if (!(quantity * listing.pricePerKg).isFinite) {
      return 'The total amount is invalid.';
    }
    return null;
  }

  String? _validatePickup(CatchListing listing, DateTime? pickup) {
    if (pickup == null) return null;
    if (!pickup.isAfter(DateTime.now())) {
      return 'Choose a pickup time in the future.';
    }
    final expected = listing.expectedArrivalAt;
    if (expected != null && pickup.isBefore(expected)) {
      return 'Pickup cannot be scheduled before the expected arrival.';
    }
    return null;
  }

  Future<void> _selectPickup(CatchListing listing) async {
    final now = DateTime.now();
    final expected = listing.expectedArrivalAt?.toLocal();
    final earliest = expected != null && expected.isAfter(now) ? expected : now;
    final firstDate = DateUtils.dateOnly(earliest);
    final existing = _pickupAt?.toLocal();
    final candidate = existing != null && existing.isAfter(earliest)
        ? existing
        : earliest.add(const Duration(hours: 1));
    final initialDate = DateUtils.dateOnly(candidate);
    final defaultLast = firstDate.add(const Duration(days: 365));
    final lastDate = initialDate.isAfter(defaultLast) ? initialDate : defaultLast;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Select preferred pickup date',
    );
    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(candidate),
      helpText: 'Select preferred pickup time',
    );
    if (!mounted || time == null) return;

    final pickup = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final latest = widget.catchesProvider.listingById(widget.listingId);
    if (latest == null || !_canRequest(latest)) return;
    final error = _validatePickup(latest, pickup);
    setState(() {
      _error = error;
      if (error == null) _pickupAt = pickup;
    });
  }

  void _submit() {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    final listing = widget.catchesProvider.listingById(widget.listingId);
    if (listing == null || !_canRequest(listing)) {
      setState(() => _error = 'This catch is no longer available for reservation.');
      return;
    }
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final pickupError = _validatePickup(listing, _pickupAt);
    if (pickupError != null) {
      setState(() => _error = pickupError);
      return;
    }
    setState(() => _isSubmitting = true);
    final error = widget.reservationsProvider.createReservation(
      listingId: listing.id,
      quantityKg: _quantity!,
      requestedPickupAt: _pickupAt,
      note: _noteController.text.trim(),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _error = error;
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reservation request submitted.')),
    );
    widget.onSaved();
  }

  Widget _panel(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: child,
      );

  Widget _summary(CatchListing listing) => _panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(listing.fishName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('${_money(listing.pricePerKg)} / kg', style: const TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('${_kg(listing.availableKg)} kg available', style: const TextStyle(color: AppColors.success)),
            const Divider(height: 28),
            Text('Fisherman: ${listing.fishermanName}'),
            const SizedBox(height: 8),
            Text('Pickup: ${listing.pickupLocation}'),
            const SizedBox(height: 4),
            Text(listing.location, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Text(
              listing.expectedArrivalAt == null
                  ? 'Arrived'
                  : 'Expected ${_dateTime(context, listing.expectedArrivalAt!)}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );

  Widget _form(CatchListing listing) {
    final validQuantity = _validateQuantity(listing) == null;
    final total = validQuantity
        ? ((_quantity! * 100).roundToDouble() / 100) * listing.pricePerKg
        : null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Request Reservation', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Provide your preferred quantity and pickup details.', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          _summary(listing),
          const SizedBox(height: 24),
          TextFormField(
            controller: _quantityController,
            enabled: !_isSubmitting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Requested quantity', hintText: 'e.g. 5', suffixText: 'kg'),
            validator: (_) => _validateQuantity(listing),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 20),
          const Text('Preferred pickup schedule (optional)'),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : () => _selectPickup(listing),
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(_pickupAt == null ? 'Select date and time' : _dateTime(context, _pickupAt!)),
          ),
          if (_pickupAt != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _isSubmitting ? null : () => setState(() { _pickupAt = null; _error = null; }),
                child: const Text('Clear pickup schedule'),
              ),
            ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _noteController,
            enabled: !_isSubmitting,
            minLines: 3,
            maxLines: 5,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Additional note (optional)', hintText: 'Enter additional pickup instructions...', alignLabelWithHint: true),
          ),
          const SizedBox(height: 20),
          _panel(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total reservation amount'),
              const SizedBox(height: 8),
              Text(total == null ? '—' : _money(total), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)),
              const SizedBox(height: 12),
              const Text('Your request is subject to the fisherman’s approval. Stock is reserved only after confirmation.', style: TextStyle(color: AppColors.textSecondary, height: 1.5)),
            ],
          )),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Semantics(liveRegion: true, child: Text(_error!, style: const TextStyle(color: AppColors.error))),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: Text(_isSubmitting ? 'Submitting...' : 'Submit Reservation'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _isSubmitting ? null : widget.onBack, child: const Text('Cancel')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([widget.authProvider, widget.catchesProvider]),
        builder: (context, child) {
          final listing = widget.catchesProvider.listingById(widget.listingId);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _isSubmitting ? null : widget.onBack,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back to catch details'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (listing != null && _canRequest(listing))
                      _form(listing)
                    else
                      const Text('This catch is unavailable, or your account cannot request a reservation.'),
                  ],
                ),
              ),
            ),
          );
        },
      );
}
