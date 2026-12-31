import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'landing_band.dart';

class LandingAbout extends StatelessWidget {
  const LandingAbout({
    super.key,
    this.imagePath = 'assets/images/landing/fishcon_about.png',
    this.onExplore,
  });
  final String imagePath;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) => LandingBand(
    builder: (wide) {
      final photo = ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
          aspectRatio: wide ? 1.24 : 1.55,
          child: Image.asset(
            imagePath,
            fit: BoxFit.cover,
            semanticLabel:
                'A fisherman showing his catch to a buyer at the landing',
            errorBuilder: (_, _, _) => ColoredBox(
              color: context.landing.surface,
              child: Icon(
                Icons.sailing_outlined,
                size: 64,
                color: context.landing.aqua,
              ),
            ),
          ),
        ),
      );
      final story = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ABOUT FISHCON',
            style: TextStyle(
              color: context.landing.aqua,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              text: 'Local catch.\n',
              children: [
                TextSpan(
                  text: 'Stronger connections.',
                  style: TextStyle(color: context.landing.primary),
                ),
              ],
            ),
            style: TextStyle(
              fontSize: wide ? 42 : 32,
              height: 1.12,
              letterSpacing: -1,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'FishCon brings small-scale Filipino fishermen and nearby buyers together before the boats even reach shore.',
            style: TextStyle(
              fontSize: 17,
              height: 1.55,
              color: context.landing.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          _role(
            context,
            Icons.sailing_outlined,
            'For fishermen',
            'Share what you caught, set a price and arrange pickup.',
          ),
          const SizedBox(height: 18),
          _role(
            context,
            Icons.shopping_basket_outlined,
            'For buyers',
            'Check nearby catches and request the kilos you need.',
          ),
          if (onExplore != null) ...[
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: onExplore,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_downward_rounded, size: 18),
              label: const Text('Explore features'),
            ),
          ],
        ],
      );
      return wide
          ? Row(
              children: [
                Expanded(child: photo),
                const SizedBox(width: 56),
                Expanded(child: story),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [photo, const SizedBox(height: 26), story],
            );
    },
  );

  Widget _role(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) => Row(
    children: [
      CircleAvatar(
        radius: 23,
        backgroundColor: context.landing.selectedBackground,
        child: Icon(icon, color: context.landing.aqua),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                color: context.landing.textSecondary,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
