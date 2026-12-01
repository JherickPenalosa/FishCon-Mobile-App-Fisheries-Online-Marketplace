import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/catch_reservation.dart';
import '../providers/auth_provider.dart';
import '../providers/reservations_provider.dart';

/// Reservation details inside the existing authenticated workspace.
/// The provider owns all permission checks, transitions, and stock changes.
class ReservationDetailsScreen extends StatefulWidget {
  const ReservationDetailsScreen({
    super.key,
    required this.reservationId,
    required this.authProvider,
    required this.reservationsProvider,
    required this.onBack,
  });

  final String reservationId;
  final AuthProvider authProvider;
  final ReservationsProvider reservationsProvider;
  final VoidCallback onBack;

  @override
  State<ReservationDetailsScreen> createState() =>
      _ReservationDetailsScreenState();
}

class _ReservationDetailsScreenState extends State<ReservationDetailsScreen> {
  bool _actionInProgress = false;
  String? _errorMessage;

  static String _quantity(double value) =>
      value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

  static String _money(double value) => '₱${value.toStringAsFixed(2)}';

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

  Color _statusColor(ReservationStatus status) => switch (status) {
        ReservationStatus.pending => AppColors.warning,
        ReservationStatus.confirmed => AppColors.success,
        ReservationStatus.declined => AppColors.error,
        ReservationStatus.completed => AppColors.primary,
        ReservationStatus.cancelled => AppColors.textMuted,
      };

  String _statusMessage(CatchReservation record, bool isFisherman) =>
      switch (record.status) {
        ReservationStatus.pending => isFisherman
            ? 'Review the requested quantity and pickup details before accepting. Stock is deducted only on confirmation.'
            : 'Your request is waiting for the fisherman to accept or decline it. Stock is not reserved yet.',
        ReservationStatus.confirmed => isFisherman
            ? 'The requested stock has been reserved. Complete the order only after the catch has arrived and pickup and payment are finished.'
            : 'Your request has been accepted. Coordinate pickup and payment with the fisherman. Contact the fisherman if you need to cancel.',
        ReservationStatus.declined =>
          'The fisherman declined this request. No stock was reserved.',
        ReservationStatus.completed =>
          'The fisherman marked this transaction as completed.',
        ReservationStatus.cancelled =>
          'This reservation has been cancelled and can no longer be changed.',
      };

  // ==========================================================
  // CONFIRMATION AND PROVIDER ACTIONS
  // ==========================================================

  Future<void> _performAction({
    required CatchReservation record,
    required String title,
    required String message,
    required String buttonLabel,
    required String successMessage,
    required String? Function(String) action,
    bool destructive = false,
  }) async {
    if (_actionInProgress) return;
    final actorId = widget.authProvider.currentUser?.id;
    if (actorId == null) return;

    setState(() {
      _actionInProgress = true;
      _errorMessage = null;
    });

    try {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Go back'),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.textOnPrimary,
                    )
                  : null,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(buttonLabel),
            ),
          ],
        ),
      );

      if (!mounted || accepted != true) return;

      // Recheck the account and reservation after the dialog closes.
      // The provider will also validate ownership, status, and stock.
      if (widget.authProvider.currentUser?.id != actorId ||
          widget.reservationId != record.id) {
        return;
      }
      final latest = widget.reservationsProvider.reservationById(record.id);
      if (latest == null || latest.status != record.status) {
        setState(() {
          _errorMessage = 'This reservation has changed. Review its current status.';
        });
        return;
      }

      final error = action(record.id);
      if (!mounted) return;
      if (error != null) {
        setState(() => _errorMessage = error);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } finally {
      if (mounted) {
        setState(() => _actionInProgress = false);
      }
    }
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool primary = false,
    bool destructive = false,
  }) {
    final callback = _actionInProgress ? null : onPressed;
    final padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 15);

    if (primary) {
      return FilledButton.icon(
        onPressed: callback,
        style: FilledButton.styleFrom(padding: padding),
        icon: Icon(icon),
        label: Text(label),
      );
    }

    return OutlinedButton.icon(
      onPressed: callback,
      style: OutlinedButton.styleFrom(
        padding: padding,
        foregroundColor: destructive ? AppColors.error : AppColors.primary,
        side: destructive ? const BorderSide(color: AppColors.error) : null,
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }

  Widget _management(CatchReservation record, bool isFisherman) {
    final provider = widget.reservationsProvider;
    final quantity = '${_quantity(record.quantityKg)} kg';
    final actions = <Widget>[
      if (isFisherman && record.isPending) ...[
        _actionButton(
          label: 'Accept reservation',
          icon: Icons.check_circle_outline,
          primary: true,
          onPressed: () => _performAction(
            record: record,
            title: 'Accept reservation?',
            message: 'Accept this request and reserve $quantity from your available stock?',
            buttonLabel: 'Accept',
            successMessage: 'Reservation confirmed successfully.',
            action: provider.confirmReservation,
          ),
        ),
        _actionButton(
          label: 'Decline reservation',
          icon: Icons.close,
          destructive: true,
          onPressed: () => _performAction(
            record: record,
            title: 'Decline reservation?',
            message: 'This request will be declined permanently. No stock will be deducted.',
            buttonLabel: 'Decline',
            successMessage: 'Reservation declined.',
            action: provider.declineReservation,
            destructive: true,
          ),
        ),
      ],
      if (!isFisherman && record.isPending)
        _actionButton(
          label: 'Cancel request',
          icon: Icons.cancel_outlined,
          destructive: true,
          onPressed: () => _performAction(
            record: record,
            title: 'Cancel your request?',
            message: 'Your pending reservation request will be cancelled permanently.',
            buttonLabel: 'Cancel request',
            successMessage: 'Reservation request cancelled.',
            action: provider.cancelReservation,
            destructive: true,
          ),
        ),
      if (isFisherman && record.isConfirmed) ...[
        _actionButton(
          label: 'Complete reservation',
          icon: Icons.task_alt,
          primary: true,
          onPressed: () => _performAction(
            record: record,
            title: 'Complete reservation?',
            message: 'Confirm that the buyer has collected the catch and payment is complete. No additional stock will be deducted.',
            buttonLabel: 'Complete',
            successMessage: 'Reservation completed successfully.',
            action: provider.completeReservation,
          ),
        ),
        _actionButton(
          label: 'Cancel reservation',
          icon: Icons.cancel_outlined,
          destructive: true,
          onPressed: () => _performAction(
            record: record,
            title: 'Cancel confirmed reservation?',
            message: 'The reservation will be cancelled and $quantity will be returned to the remaining stock. A paused listing will remain paused.',
            buttonLabel: 'Cancel reservation',
            successMessage: 'Reservation cancelled and stock restored.',
            action: provider.cancelReservation,
            destructive: true,
          ),
        ),
      ],
    ];

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(actions.isEmpty ? 'Reservation status' : 'Manage reservation'),
          const SizedBox(height: 12),
          Text(
            _statusMessage(record, isFisherman),
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error, height: 1.5),
              ),
            ),
          ],
          if (_actionInProgress) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          for (final action in actions) ...[
            const SizedBox(height: 14),
            action,
          ],
        ],
      ),
    );
  }

  // ==========================================================
  // RESERVATION DETAILS
  // ==========================================================

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      );

  Widget _panel({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: child,
      );

  Widget _field(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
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

  Widget _details(BuildContext context, CatchReservation record, bool isFisherman) {
    final pickupAt = record.requestedPickupAt;
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SelectableText(
                record.id,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              Text(
                record.status.label,
                style: TextStyle(
                  color: _statusColor(record.status),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            record.fishName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 16),
          _field(isFisherman ? 'Buyer' : 'Fisherman',
              isFisherman ? record.buyerName : record.fishermanName),
          _field('Catch reference', record.listingId),
          _field('Requested quantity', '${_quantity(record.quantityKg)} kg'),
          _field('Price per kilogram', _money(record.pricePerKg)),
          _field('Pickup location', record.pickupLocation),
          _field('Preferred pickup', pickupAt == null
              ? 'To be arranged' : _dateTime(context, pickupAt)),
          _field('Buyer note', record.note.isEmpty ? 'No additional note' : record.note),
          _field('Submitted', _dateTime(context, record.createdAt)),
          _field('Last updated', _dateTime(context, record.updatedAt)),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 14),
          const Text('Total reservation amount',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          SelectableText(
            _money(record.totalPrice),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Payment is arranged directly between buyer and fisherman. No online payment is processed by this prototype.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.authProvider,
        widget.reservationsProvider,
      ]),
      builder: (context, child) {
        final user = widget.authProvider.currentUser;
        final record = widget.reservationsProvider.reservationById(widget.reservationId);
        final isFisherman = user?.isFisherman ?? false;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _actionInProgress ? null : widget.onBack,
                      icon: const Icon(Icons.arrow_back),
                      label: Text(isFisherman ? 'Back to order requests' : 'Back to my orders'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Reservation Details',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (user == null || record == null)
                    const Text(
                      'Reservation not found or you do not have permission to view it.',
                      style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final details = _details(context, record, isFisherman);
                        final management = _management(record, isFisherman);
                        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                        if (constraints.maxWidth < 850 * scale) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [details, const SizedBox(height: 20), management],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: details),
                            const SizedBox(width: 20),
                            Expanded(flex: 4, child: management),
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
