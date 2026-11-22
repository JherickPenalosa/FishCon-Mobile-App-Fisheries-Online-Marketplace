import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_user.dart';

/// A role-specific walkthrough. Previews do not create accounts or orders.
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
  int _selectedStep = 0;
  final _stepKeys = List.generate(3, (_) => GlobalKey());

  static const _fishermanSteps = [
    _GuideStep(
      title: 'Create your account',
      description: 'Choose Fisherman when registering. Add your contact number '
          'and location so buyers know which community you serve.',
      note: 'Your contact number helps buyers reach you.',
    ),
    _GuideStep(
      title: 'Share your catch',
      description: 'Add catch photos, the fish name, price, available quantity, '
          'and pickup details. Keep availability up to date.',
      note: 'Clear catch details help buyers plan their purchase.',
    ),
    _GuideStep(
      title: 'Confirm and arrange pickup',
      description: 'Review reservation requests and confirm those you can '
          'fulfill. Agree on the pickup details with your buyer.',
      note: 'A request needs your confirmation before pickup.',
    ),
  ];

  static const _buyerSteps = [
    _GuideStep(
      title: 'Create your account',
      description: 'Choose Buyer when registering. Add your contact number '
          'and location to connect with local fishermen.',
      note: 'Email is optional when creating your account.',
    ),
    _GuideStep(
      title: 'Find a local catch',
      description: 'Browse catches near you. Check the price, quantity, '
          'and pickup location, or ask the fisherman for more details.',
      note: 'Check availability before requesting a reservation.',
    ),
    _GuideStep(
      title: 'Request a reservation',
      description: 'Choose your quantity and preferred pickup time. Send your '
          'request and wait for the fisherman to confirm the arrangement.',
      note: 'Sending a request does not automatically confirm your order.',
    ),
  ];

  List<_GuideStep> get _steps => _selectedRole == UserRole.fisherman
      ? _fishermanSteps
      : _buyerSteps;

  void _selectRole(UserRole role) {
    if (_selectedRole == role) return;
    setState(() {
      _selectedRole = role;
      _selectedStep = 0;
    });
  }

  void _selectStep(int index, {required bool scrollToStep}) {
    if (_selectedStep == index) return;
    setState(() => _selectedStep = index);
    if (!scrollToStep) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _stepKeys[index].currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    });
  }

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
                    final wide =
                        contentConstraints.maxWidth >= 1000 * textScale;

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
                            'From fresh catch to confirmed pickup.',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: wide ? 40 : 30,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Choose your role and explore each step.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 17,
                            height: 1.6,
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
                        const SizedBox(height: 32),
                        if (wide) ...[
                          _desktopSteps(),
                          const SizedBox(height: 24),
                          _animatedDetail(_selectedStep, wide: true),
                        ] else
                          _mobileSteps(),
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

  Widget _desktopSteps() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var index = 0; index < _steps.length; index++) ...[
          Expanded(
            child: _StepButton(
              number: index + 1,
              title: _steps[index].title,
              selected: index == _selectedStep,
              onPressed: () => _selectStep(index, scrollToStep: false),
            ),
          ),
          if (index < _steps.length - 1)
            const SizedBox(
              width: 32,
              child: Divider(color: AppColors.border, thickness: 1),
            ),
        ],
      ],
    );
  }

  Widget _mobileSteps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < _steps.length; index++) ...[
          SizedBox(
            key: _stepKeys[index],
            child: _StepButton(
              number: index + 1,
              title: _steps[index].title,
              selected: index == _selectedStep,
              onPressed: () => _selectStep(index, scrollToStep: true),
            ),
          ),
          if (index == _selectedStep)
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 20),
              child: _animatedDetail(index, wide: false),
            ),
          if (index < _steps.length - 1)
            const Divider(color: AppColors.divider, height: 20),
        ],
      ],
    );
  }

  Widget _animatedDetail(int index, {required bool wide}) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('${_selectedRole.name}-$index-$wide'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: child,
      ),
      child: _detail(index, wide: wide),
    );
  }

  Widget _detail(int index, {required bool wide}) {
    final step = _steps[index];
    final explanation = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STEP 0${index + 1} / 03',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        if (wide) ...[
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              step.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          step.description,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          step.note,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            height: 1.6,
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(wide ? 32 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 9, child: explanation),
                const SizedBox(width: 40),
                Expanded(
                  flex: 10,
                  child: _GuidePreview(role: _selectedRole, step: index),
                ),
              ],
            )
          else ...[
            explanation,
            const SizedBox(height: 24),
            _GuidePreview(role: _selectedRole, step: index),
          ],
          const SizedBox(height: 28),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (index > 0)
                TextButton(
                  onPressed: () =>
                      _selectStep(index - 1, scrollToStep: !wide),
                  child: const Text('Previous step'),
                ),
              FilledButton(
                onPressed: index == _steps.length - 1
                    ? widget.onGetStartedPressed
                    : () => _selectStep(index + 1, scrollToStep: !wide),
                child: Text(
                  index == _steps.length - 1 ? 'Get Started' : 'Next step',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.number,
    required this.title,
    required this.selected,
    required this.onPressed,
  });

  final int number;
  final String title;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: 'Step $number: $title',
      child: Material(
        color: selected
            ? AppColors.selectedBackground
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          hoverColor: AppColors.selectedBackground,
          focusColor: AppColors.headerStart,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? AppColors.primary
                          : AppColors.surfaceElevated,
                    ),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: Text(
                        '0$number',
                        style: TextStyle(
                          color: selected
                              ? AppColors.textOnPrimary
                              : AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuidePreview extends StatelessWidget {
  const _GuidePreview({required this.role, required this.step});

  final UserRole role;
  final int step;

  @override
  Widget build(BuildContext context) {
    final fisherman = role == UserRole.fisherman;
    final title = switch (step) {
      0 => 'Your local connection starts here',
      1 => 'Bangus',
      _ => '2 kg of Bangus',
    };
    final fields = switch (step) {
      0 => {
          'Name': fisherman ? 'Juan Dela Cruz' : 'Maria Santos',
          'Role': role.label,
          'Contact': '09•• ••• ••••',
          'Location': 'Barangay 9, Cabadbaran City',
        },
      1 => {
          'Price': '₱180 / kg',
          'Available': '20 kg',
          'Pickup': 'Barangay 9 landing area',
        },
      _ => {
          (fisherman ? 'Buyer' : 'Fisherman'):
              fisherman ? 'Maria Santos' : 'Juan Dela Cruz',
          'Quantity': '2 kg',
          'Total': '₱360',
          'Pickup': 'To be agreed with the fisherman',
        },
    };

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.headerEnd,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.headerStart),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'EXAMPLE',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 23,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 20),
          for (final entry in fields.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _PreviewRow(label: entry.key, value: entry.value),
            ),
          const Divider(color: AppColors.headerStart, height: 20),
          Text(
            switch (step) {
              0 => 'Email is optional.',
              1 => 'Available for reservation requests',
              _ => fisherman
                  ? 'Awaiting your confirmation'
                  : 'Waiting for the fisherman’s confirmation',
            },
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(
      color: AppColors.textSecondary,
      fontSize: 14,
      height: 1.5,
    );
    const valueStyle = TextStyle(
      color: AppColors.textPrimary,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.5,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (constraints.maxWidth < 340 * textScale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: labelStyle),
              const SizedBox(height: 3),
              Text(value, style: valueStyle),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 96, child: Text(label, style: labelStyle)),
            const SizedBox(width: 12),
            Expanded(child: Text(value, style: valueStyle)),
          ],
        );
      },
    );
  }
}

class _GuideStep {
  const _GuideStep({
    required this.title,
    required this.description,
    required this.note,
  });

  final String title;
  final String description;
  final String note;
}