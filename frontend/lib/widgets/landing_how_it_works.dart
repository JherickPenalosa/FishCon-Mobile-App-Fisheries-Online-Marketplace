import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_user.dart';

/// Explains the three main steps for each role on the public landing page.
class LandingHowItWorks extends StatefulWidget {
  const LandingHowItWorks({
    super.key,
    required this.onGetStartedPressed,
  });

  final VoidCallback onGetStartedPressed;

  @override
  State<LandingHowItWorks> createState() => _LandingHowItWorksState();
}

class _LandingHowItWorksState extends State<LandingHowItWorks> {
  UserRole _selectedRole = UserRole.fisherman;

  static const _fishermanSteps = [
    _GuideStep(
      title: 'Create your account',
      description: 'Choose Fisherman when registering. Add your contact number '
          'and location so buyers know which community you serve.',
    ),
    _GuideStep(
      title: 'Share your catch',
      description: 'Post catch photos, the fish name, price, available quantity, '
          'and pickup details. Keep availability up to date.',
    ),
    _GuideStep(
      title: 'Confirm and arrange pickup',
      description: 'Review reservation requests and confirm those you can '
          'fulfill. Coordinate the pickup details with your buyer.',
    ),
  ];

  static const _buyerSteps = [
    _GuideStep(
      title: 'Create your account',
      description: 'Choose Buyer when registering. Add your contact number '
          'and location to help connect you with local fishermen.',
    ),
    _GuideStep(
      title: 'Find a local catch',
      description: 'Browse available catches and check the price, quantity, '
          'and pickup location. Ask the fisherman if you need more details.',
    ),
    _GuideStep(
      title: 'Request a reservation',
      description: 'Choose your quantity and preferred pickup time. Send the '
          'request and wait for the fisherman’s confirmation before pickup.',
    ),
  ];

  void _selectRole(UserRole role) {
    if (_selectedRole == role) return;
    setState(() => _selectedRole = role);
  }

  @override
  Widget build(BuildContext context) {
    final steps = _selectedRole == UserRole.fisherman
        ? _fishermanSteps
        : _buyerSteps;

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
              vertical: width >= 900 ? 80 : 56,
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
                        contentConstraints.maxWidth >= 960 * textScale;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'HOW IT WORKS',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          header: true,
                          child: Text(
                            'Start with your role. Follow three simple steps.',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: wide ? 40 : 30,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            for (final role in UserRole.values)
                              ChoiceChip(
                                label: Text(role == UserRole.fisherman
                                    ? 'I’m a fisherman'
                                    : 'I’m a buyer'),
                                selected: _selectedRole == role,
                                showCheckmark: false,
                                selectedColor: AppColors.selectedBackground,
                                labelStyle: TextStyle(
                                  color: _selectedRole == role
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                                onSelected: (_) => _selectRole(role),
                              ),
                          ],
                        ),
                        const SizedBox(height: 36),
                        Semantics(
                          liveRegion: true,
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (int i = 0; i < steps.length; i++)
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: i < steps.length - 1 ? 32 : 0,
                                          ),
                                          child: _step(steps[i], i, wide: true),
                                        ),
                                      ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    for (int i = 0; i < steps.length; i++) ...[
                                      _step(steps[i], i, wide: false),
                                      if (i < steps.length - 1)
                                        const Divider(height: 32),
                                    ],
                                  ],
                                ),
                        ),
                        const SizedBox(height: 40),
                        const Divider(height: 1),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 24,
                          runSpacing: 16,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Ready to connect with your community?',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                                height: 1.6,
                              ),
                            ),
                            FilledButton(
                              onPressed: widget.onGetStartedPressed,
                              child: const Text('Get Started'),
                            ),
                          ],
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

  Widget _step(_GuideStep step, int index, {required bool wide}) {
    final number = Text(
      '0${index + 1}',
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 21,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          step.description,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            height: 1.75,
          ),
        ),
      ],
    );

    if (wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [number, const Divider(height: 32), content],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 40, child: number),
        Expanded(child: content),
      ],
    );
  }
}

class _GuideStep {
  const _GuideStep({required this.title, required this.description});

  final String title;
  final String description;
}