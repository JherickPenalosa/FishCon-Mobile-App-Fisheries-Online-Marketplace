import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// An explanatory walkthrough using illustrative data, separate from accounts.
class LandingFeatures extends StatefulWidget {
  const LandingFeatures({super.key});

  @override
  State<LandingFeatures> createState() => _LandingFeaturesState();
}

class _LandingFeaturesState extends State<LandingFeatures> {
  int _selectedIndex = 0;

  static const _features = [
    _Feature(
      title: 'Catch sharing',
      description: 'Share the fish, price, available quantity, and pickup details.',
      previewTitle: 'Example catch listing',
      note: 'Illustrative listing. Prices and availability are sample data.',
    ),
    _Feature(
      title: 'Local catch alerts',
      description: 'Help buyers in the same city or municipality and barangay '
          'discover newly posted catches.',
      previewTitle: 'Example local alert',
      note: 'SMS demonstration only. No text message is sent.',
    ),
    _Feature(
      title: 'Structured reservations',
      description: 'Request a quantity and pickup time, then wait for '
          'the fisherman’s confirmation.',
      previewTitle: 'Example reservation request',
      note: 'A request is confirmed only after the fisherman accepts it.',
    ),
    _Feature(
      title: 'Direct conversations',
      description: 'Ask questions and clarify pickup arrangements in one place.',
      previewTitle: 'Example conversation',
      note: 'Illustrative messages showing how pickup details can be clarified.',
    ),
  ];

  void _select(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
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
          color: AppColors.navbarBackground,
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
                        contentConstraints.maxWidth >= 1000 * textScale;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'FEATURES',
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
                            'A clearer path from catch to pickup.',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: wide ? 40 : 30,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Select a feature to explore a simple example.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 36),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: _selectors()),
                              const SizedBox(width: 56),
                              Expanded(flex: 6, child: _preview()),
                            ],
                          )
                        else ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (int i = 0; i < _features.length; i++)
                                ChoiceChip(
                                  label: Text(_features[i].title),
                                  selected: _selectedIndex == i,
                                  showCheckmark: false,
                                  selectedColor: AppColors.selectedBackground,
                                  labelStyle: TextStyle(
                                    color: _selectedIndex == i
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                  onSelected: (_) => _select(i),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _features[_selectedIndex].description,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _preview(),
                        ],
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

  Widget _selectors() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < _features.length; i++)
          Semantics(
            selected: _selectedIndex == i,
            child: TextButton(
              onPressed: () => _select(i),
              style: TextButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                backgroundColor: _selectedIndex == i
                    ? AppColors.selectedBackground
                    : Colors.transparent,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '0${i + 1}',
                    style: const TextStyle(color: AppColors.primary),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _features[i].title,
                          style: TextStyle(
                            color: _selectedIndex == i
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _features[i].description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _preview() {
    final feature = _features[_selectedIndex];
    return Container(
      constraints: const BoxConstraints(minHeight: 440),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.headerEnd,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'FEATURE PREVIEW',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(feature.previewTitle,
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(height: 32),
            _sampleContent(),
            const SizedBox(height: 24),
            Text(
              feature.note,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sampleContent() {
    switch (_selectedIndex) {
      case 0:
        return _details(const {
          'Fish': 'Galunggong',
          'Fisherman': 'Juan Dela Cruz',
          'Barangay': 'San Roque',
          'Available': '12 kg',
          'Price': '₱160 / kg',
          'Pickup': 'Barangay fish landing area',
        });
      case 1:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New catch nearby',
                style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
            SizedBox(height: 12),
            Text(
              'Juan posted Galunggong in your barangay. '
              'View the listing for availability and pickup details.',
              style: TextStyle(fontSize: 16, height: 1.7),
            ),
            Divider(height: 32),
            Text('SMS preview',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600)),
            SizedBox(height: 12),
            Text(
              'FishCon: Juan posted Galunggong in Brgy. San Roque. '
              '12 kg at PHP160/kg. Pickup: fish landing area. '
              'Open FishCon to request.',
              style: TextStyle(fontSize: 16, height: 1.7),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _details(const {
              'Buyer': 'Maria Santos',
              'Fish': 'Galunggong',
              'Quantity': '2 kg',
              'Estimated total': '₱320',
              'Requested pickup': 'Today, 4:00 PM',
            }),
            const SizedBox(height: 16),
            const Text(
              'Awaiting fisherman’s confirmation',
              style: TextStyle(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _message('Maria · Buyer', 'Where can I pick up the fish?',
                fromBuyer: true),
            const SizedBox(height: 16),
            _message('Juan · Fisherman',
                'At the barangay fish landing area. '
                'Please include your preferred time in the reservation request.',
                fromBuyer: false),
          ],
        );
    }
  }

  Widget _details(Map<String, String> values) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in values.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text('${entry.key}:',
                    style: const TextStyle(color: AppColors.textSecondary)),
                Text(entry.value,
                    style: const TextStyle(color: AppColors.textPrimary)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _message(String sender, String body, {required bool fromBuyer}) {
    return Align(
      alignment: fromBuyer ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: fromBuyer
                ? AppColors.selectedBackground
                : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sender,
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(body, style: const TextStyle(fontSize: 16, height: 1.6)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature({
    required this.title,
    required this.description,
    required this.previewTitle,
    required this.note,
  });

  final String title;
  final String description;
  final String previewTitle;
  final String note;
}