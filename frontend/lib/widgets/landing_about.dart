import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Introduces FishCon and the local community it is designed to serve.
class LandingAbout extends StatelessWidget {
  const LandingAbout({super.key});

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
              vertical: width >= 900 ? 88 : 56,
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
                        contentConstraints.maxWidth >= 960 * textScale;

                    if (useColumns) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _introduction(wide: true),
                          ),
                          const SizedBox(width: 80),
                          Expanded(
                            flex: 6,
                            child: _story(context, wide: true),
                          ),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _introduction(wide: false),
                        const SizedBox(height: 36),
                        _story(context, wide: false),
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
                fontSize: wide ? 46 : 34,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: -0.8,
              ),
              children: const [
                TextSpan(text: 'Built around\n'),
                TextSpan(
                  text: 'local communities.',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: const Text(
            'A simpler way for fishermen and buyers to find each other.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 18,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _story(BuildContext context, {required bool wide}) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 3,
          color: AppColors.primary,
        ),
        const SizedBox(height: 24),
        Text(
          'From the shoreline to your community.',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'FishCon brings small-scale fishermen and local buyers together '
          'in one place. It is designed to help fishermen share their catch '
          'and make it easier for people nearby to discover what is available.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: wide ? 18 : 16,
            height: 1.75,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'A listing gives buyers a starting point: the fish, its price, '
          'available quantity, and pickup details. From there, they can '
          'ask questions and request a reservation, while the fisherman '
          'confirms the arrangement.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: wide ? 18 : 16,
            height: 1.75,
          ),
        ),
      ],
    );
  }
}