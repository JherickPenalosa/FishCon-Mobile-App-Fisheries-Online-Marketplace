import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/catch_reservation.dart';

/// Shared reservation preview for My Orders and Order Requests.
/// The parent supplies an authorized record and handles navigation/actions.
class ReservationCard extends StatelessWidget {
  const ReservationCard({
    super.key,
    required this.reservation,
    required this.isFisherman,
    required this.onViewDetails,
  });

  final CatchReservation reservation;
  final bool isFisherman;
  final VoidCallback onViewDetails;

  Color get _statusColor => switch (reservation.status) {
        ReservationStatus.pending => AppColors.warning,
        ReservationStatus.confirmed => AppColors.success,
        ReservationStatus.declined => AppColors.error,
        ReservationStatus.completed => AppColors.primary,
        ReservationStatus.cancelled => AppColors.textMuted,
      };

  static String _kg(double value) =>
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

  Widget _field(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _status() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _statusColor),
      ),
      child: Text(
        reservation.status.label,
        semanticsLabel: 'Status: ${reservation.status.label}',
        style: TextStyle(
          color: _statusColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pickupAt = reservation.requestedPickupAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                reservation.fishName,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              _status(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Reservation ID: ${reservation.id}',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Requested ${_dateTime(context, reservation.createdAt)}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          _field(
            isFisherman ? 'Buyer' : 'Fisherman',
            isFisherman ? reservation.buyerName : reservation.fishermanName,
          ),
          _field('Requested quantity', '${_kg(reservation.quantityKg)} kg'),
          _field('Price per kilogram', '${_money(reservation.pricePerKg)} / kg'),
          const Text(
            'Total reservation amount',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            _money(reservation.totalPrice),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          _field('Pickup location', reservation.pickupLocation),
          _field(
            'Preferred pickup schedule',
            pickupAt == null ? 'To be arranged' : _dateTime(context, pickupAt),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: onViewDetails,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            ),
            child: const Text('View details'),
          ),
        ],
      ),
    );
  }
}
