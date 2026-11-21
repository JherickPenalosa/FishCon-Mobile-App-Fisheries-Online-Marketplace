import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'fishcon_brand.dart';

/// Closing brand area and navigation for the public landing page.
class LandingFooter extends StatelessWidget {
  const LandingFooter({
    super.key,
    required this.onHomePressed,
    required this.onAboutPressed,
    required this.onFeaturesPressed,
    required this.onHowItWorksPressed,
    required this.onLoginPressed,
    required this.onGetStartedPressed,
  });

  final VoidCallback onHomePressed;
  final VoidCallback onAboutPressed;
  final VoidCallback onFeaturesPressed;
  final VoidCallback onHowItWorksPressed;
  final VoidCallback onLoginPressed;
  final VoidCallback onGetStartedPressed;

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

        return Material(
          color: AppColors.navbarBackground,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  40,
                  horizontalPadding,
                  20,
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: LayoutBuilder(
                      builder: (context, contentConstraints) {
                        final textScale =
                            MediaQuery.textScalerOf(context).scale(16) / 16;
                        final wide =
                            contentConstraints.maxWidth >= 900 * textScale;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: _brand()),
                                  const SizedBox(width: 48),
                                  Expanded(flex: 6, child: _links(wide: true)),
                                ],
                              )
                            else ...[
                              _brand(),
                              const SizedBox(height: 24),
                              _links(wide: false),
                            ],
                            const SizedBox(height: 28),
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 24,
                              runSpacing: 8,
                              children: [
                                Text(
                                  '© ${DateTime.now().year} FishCon.',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                                _link('Back to top', onHomePressed),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _brand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: FishConBrand(
              fontSize: 26,
              showTagline: true,
              onTap: onHomePressed,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: const Text(
            'Connecting local fishermen and buyers, '
            'one community at a time.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }

  Widget _links({required bool wide}) {
    final alignment = wide ? WrapAlignment.end : WrapAlignment.start;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: alignment,
          spacing: 4,
          runSpacing: 4,
          children: [
            _link('Home', onHomePressed),
            _link('About', onAboutPressed),
            _link('Features', onFeaturesPressed),
            _link('How It Works', onHowItWorksPressed),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: alignment,
          spacing: 4,
          runSpacing: 4,
          children: [
            _link('Log In', onLoginPressed),
            _link('Create an account', onGetStartedPressed, emphasized: true),
          ],
        ),
      ],
    );
  }

  Widget _link(
    String label,
    VoidCallback onPressed, {
    bool emphasized = false,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor:
            emphasized ? AppColors.primary : AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        minimumSize: const Size(48, 48),
      ),
      child: Text(label),
    );
  }
}