import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'landing_band.dart';

class LandingFeatures extends StatefulWidget {
  const LandingFeatures({super.key});
  @override
  State<LandingFeatures> createState() => _LandingFeaturesState();
}

class _LandingFeaturesState extends State<LandingFeatures> {
  static const features = [
    (
      Icons.set_meal_outlined,
      'Catch sharing',
      'List the fish, price, quantity and pickup point.',
    ),
    (
      Icons.notifications_active_outlined,
      'Local catch alerts',
      'See new catches in your barangay.',
    ),
    (
      Icons.receipt_long_outlined,
      'Reservation requests',
      'Choose a quantity and check the total.',
    ),
    (
      Icons.forum_outlined,
      'Direct conversations',
      'Agree on a pickup time with the fisherman.',
    ),
  ];
  int selected = 0;
  int kilos = 2;

  @override
  Widget build(BuildContext context) => LandingBand(
    builder: (wide) {
      final options = Column(
        children: [
          for (var i = 0; i < features.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Semantics(
                selected: i == selected,
                button: true,
                child: Material(
                  color: i == selected
                      ? context.landing.selectedBackground
                      : context.landing.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: i == selected
                          ? context.landing.aqua
                          : context.landing.divider,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => selected = i),
                    hoverColor: context.landing.surfaceElevated,
                    child: Padding(
                      padding: EdgeInsets.all(wide ? 20 : 14),
                      child: Row(
                        children: [
                          Icon(
                            features[i].$1,
                            color: i == selected
                                ? context.landing.aqua
                                : context.landing.textSecondary,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  features[i].$2,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: i == selected
                                        ? context.landing.aqua
                                        : context.landing.textPrimary,
                                  ),
                                ),
                                if (wide) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    features[i].$3,
                                    style: TextStyle(
                                      color: context.landing.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            wide
                                ? Icons.chevron_right
                                : Icons.keyboard_arrow_down,
                            color: i == selected
                                ? context.landing.aqua
                                : context.landing.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
      final preview = Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.landing.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.landing.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              alignment: Alignment.bottomLeft,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: wide ? 192 : 140,
                  child: Image.asset(
                    'assets/images/catches/galunggong_1.jpg',
                    fit: BoxFit.cover,
                    semanticLabel: 'Fresh galunggong',
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.set_meal, size: 48),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xed071a2a)],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Galunggong   •   ₱160/kg',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._example(),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Text(
                      'Sample listing · Prices and availability are for demonstration only.',
                      style: TextStyle(
                        color: context.landing.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'FEATURES',
            style: TextStyle(
              color: context.landing.aqua,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'From catch to pickup',
            style: TextStyle(
              fontSize: wide ? 40 : 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Select a feature to follow a catch through FishCon.',
            style: TextStyle(
              fontSize: 17,
              color: context.landing.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: options),
                const SizedBox(width: 36),
                Expanded(flex: 6, child: preview),
              ],
            )
          else ...[
            options,
            const SizedBox(height: 10),
            preview,
          ],
        ],
      );
    },
  );

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Icon(icon, size: 21, color: context.landing.aqua),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 16, height: 1.45)),
        ),
      ],
    ),
  );
  List<Widget> _example() => switch (selected) {
    0 => [
      _line(Icons.person_outline, 'Juan Dela Cruz'),
      _line(Icons.scale_outlined, '12 kg available'),
      _line(Icons.location_on_outlined, 'San Roque fish landing'),
    ],
    1 => [
      _line(Icons.notifications_active_outlined, 'New catch in San Roque'),
      const SizedBox(height: 10),
      Text(
        'Juan Dela Cruz just listed 12 kg of galunggong near you. Pickup is at the barangay fish landing.',
        style: TextStyle(height: 1.6, color: context.landing.textSecondary),
      ),
    ],
    2 => [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          IconButton.outlined(
            tooltip: 'Remove one kilogram',
            onPressed: kilos > 1 ? () => setState(() => kilos--) : null,
            icon: const Icon(Icons.remove),
          ),
          Text('$kilos kg'),
          IconButton.outlined(
            tooltip: 'Add one kilogram',
            onPressed: kilos < 12 ? () => setState(() => kilos++) : null,
            icon: const Icon(Icons.add),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              'Total ₱${kilos * 160}',
              style: TextStyle(
                fontSize: 19,
                color: context.landing.aqua,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      _line(
        Icons.schedule,
        'The fisherman confirms the quantity and pickup time.',
      ),
    ],
    _ => [
      _bubble('Can I pick up $kilos kg at 8 AM?', true),
      const SizedBox(height: 8),
      _bubble('Yes, see you at the San Roque landing!', false),
    ],
  };
  Widget _bubble(String message, bool buyer) => Align(
    alignment: buyer ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: buyer
            ? context.landing.selectedBackground
            : context.landing.inputBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message),
    ),
  );
}
