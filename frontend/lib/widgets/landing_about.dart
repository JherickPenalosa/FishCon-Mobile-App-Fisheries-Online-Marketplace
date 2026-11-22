import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Introduces FishCon through the people and community it serves.
class LandingAbout extends StatelessWidget {
  const LandingAbout({
    super.key,
    this.imagePath = 'assets/images/landing/fishcon_about.png',
  });

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPadding = width >= 1200
            ? 48.0
            : width >= 600
                ? 32.0
                : 20.0;

        return ColoredBox(
          color: AppColors.background,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: width >= 900 ? 80 : 48,
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: LayoutBuilder(
                  builder: (context, contentConstraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final useColumns =
                        contentConstraints.maxWidth >= 1000 * textScale;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (useColumns)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 11,
                                child: _communityPhoto(),
                              ),
                              const SizedBox(width: 64),
                              Expanded(
                                flex: 9,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _introduction(wide: true),
                                    const SizedBox(height: 20),
                                    _details(wide: true),
                                  ],
                                ),
                              ),
                            ],
                          )
                        else ...[
                          _introduction(wide: false),
                          const SizedBox(height: 28),
                          _communityPhoto(),
                          const SizedBox(height: 24),
                          _details(wide: false),
                        ],
                        SizedBox(height: useColumns ? 32 : 36),
                        const Divider(
                          color: AppColors.divider,
                          height: 1,
                        ),
                        const SizedBox(height: 28),
                        _audiences(
                          sideBySide:
                              contentConstraints.maxWidth >= 680 * textScale,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _communityPhoto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              semanticLabel:
                  'A local fisherman and buyer discussing fresh catch '
                  'at a Philippine coastal landing area.',
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(
                  color: AppColors.surface,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Local fishermen. Local connections.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 18,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'From our shores to your community.',
          textAlign: TextAlign.left,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _introduction({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ABOUT FISHCON',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: wide ? 44 : 34,
                fontWeight: FontWeight.w700,
                height: 1.12,
                letterSpacing: -0.8,
              ),
              children: const [
                TextSpan(text: 'Local catch.\n'),
                TextSpan(
                  text: 'Stronger connections.',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'FishCon connects small-scale Filipino fishermen with buyers '
          'in their local communities.',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: wide ? 18 : 17,
            height: 1.65,
          ),
        ),
      ],
    );
  }

  Widget _details({required bool wide}) {
    return Text(
      'By bringing catch information and reservation requests together, '
      'it helps fishermen share what they have and buyers plan their '
      'purchase before arranging pickup.',
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: wide ? 17 : 16,
        height: 1.75,
      ),
    );
  }

  Widget _audiences({required bool sideBySide}) {
    const fisherman = _AudienceStatement(
      title: 'For fishermen',
      message: 'Give your daily catch a place to be discovered.',
    );
    const buyer = _AudienceStatement(
      title: 'For buyers',
      message: 'Find fresh catch closer to home.',
    );

    if (sideBySide) {
      return const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: fisherman),
            SizedBox(width: 32),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.divider,
            ),
            SizedBox(width: 32),
            Expanded(child: buyer),
          ],
        ),
      );
    }

    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fisherman,
        SizedBox(height: 24),
        buyer,
      ],
    );
  }
}

class _AudienceStatement extends StatelessWidget {
  const _AudienceStatement({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}