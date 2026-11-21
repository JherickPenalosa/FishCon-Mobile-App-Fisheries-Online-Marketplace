import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The introductory Home section of FishCon's public landing page.
///
/// Text and buttons remain separate from the background photograph.
class LandingHero extends StatelessWidget {
  const LandingHero({
    super.key,
    required this.onGetStartedPressed,
    this.onDiscoverPressed,
    this.backgroundImagePath,
  });

  final VoidCallback onGetStartedPressed;

  /// The secondary button appears when an introduction section is available.
  final VoidCallback? onDiscoverPressed;

  /// An asset path registered in pubspec.yaml.
  ///
  /// Leave null until the hero photograph is ready.
  /// A navy background is used when no image is provided or loading fails.
  final String? backgroundImagePath;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 900;
        final horizontalPadding = width >= 1200
            ? 48.0
            : width >= 600
                ? 32.0
                : 20.0;

        final minimumHeight = (MediaQuery.sizeOf(context).height - 80)
            .clamp(560.0, 820.0)
            .toDouble();

        final headlineSize = (width * 0.055)
            .clamp(36.0, 68.0)
            .toDouble();

        final imagePath = backgroundImagePath;

        return ClipRect(
          child: SizedBox(
            width: double.infinity,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: AppColors.headerEnd),
                ),
                if (imagePath != null && imagePath.trim().isNotEmpty)
                  if (isDesktop)
                    Positioned(
                      top: 0,
                      right: 0,
                      bottom: 0,
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (bounds) {
                            return const LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.white,
                                Colors.white,
                              ],
                              stops: [0, 0.28, 1],
                            ).createShader(bounds);
                          },
                          child: _photo(imagePath, fit: BoxFit.contain),
                        ),
                      ),
                    )
                  else
                    Positioned.fill(
                      child: _photo(imagePath, fit: BoxFit.cover),
                    ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: isDesktop
                              ? const [
                                  AppColors.heroOverlayStart,
                                  AppColors.heroOverlayMiddle,
                                  AppColors.heroOverlayEnd,
                                ]
                              : const [
                                  Color(0xF2041333),
                                  Color(0xE6092363),
                                  Color(0x99041333),
                                ],
                          stops: const [0, 0.48, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: minimumHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: isDesktop ? 64 : 48,
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1280,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isDesktop ? 560 : 640,
                            ),
                            child: _content(
                              headlineSize: headlineSize,
                              isDesktop: isDesktop,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The desktop frame follows the landscape asset's 16:9 proportions.
  /// Contain preserves the photograph; the mask blends its left edge into navy.
  Widget _photo(String path, {required BoxFit fit}) {
    return Image.asset(
      path,
      fit: fit,
      alignment: Alignment.centerRight,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) {
        return const SizedBox.expand();
      },
    );
  }

  Widget _content({
    required double headlineSize,
    required bool isDesktop,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LOCAL CONNECTIONS, FRESH OPPORTUNITIES',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: isDesktop ? 13 : 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: headlineSize,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                height: 1.08,
              ),
              children: const [
                TextSpan(
                  text: 'Fresh Catch.\n',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: 'Better Market.',
                  style: TextStyle(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Connecting local fishermen and buyers in their communities, '
            'making it simpler to share catches, find fresh seafood, '
            'and request reservations.',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isDesktop ? 18 : 16,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: onGetStartedPressed,
              child: const Text('Get Started'),
            ),
            if (onDiscoverPressed != null)
              OutlinedButton(
                onPressed: onDiscoverPressed,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(
                    color: AppColors.textSecondary,
                  ),
                ),
                child: const Text('Discover FishCon'),
              ),
          ],
        ),
        const SizedBox(height: 36),
        const Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _AudienceLabel('For local fishermen'),
            _AudienceLabel('For everyday buyers'),
            _AudienceLabel('Built for community'),
          ],
        ),
      ],
    );
  }
}

class _AudienceLabel extends StatelessWidget {
  const _AudienceLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
    );
  }
}