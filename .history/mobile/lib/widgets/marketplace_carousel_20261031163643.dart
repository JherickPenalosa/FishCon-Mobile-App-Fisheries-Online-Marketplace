import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'catch_photo.dart';

/// Compact, manually controlled marketplace banner.
///
/// These images introduce the marketplace; they do not indicate
/// current stock or verify fish freshness.
class MarketplaceCarousel extends StatefulWidget {
  const MarketplaceCarousel({super.key});

  @override
  State<MarketplaceCarousel> createState() =>
      _MarketplaceCarouselState();
}

class _MarketplaceCarouselState extends State<MarketplaceCarousel> {
  final _pageController = PageController();

  int _selectedIndex = 0;

  static const _slides = [
    _CarouselSlide(
      fishName: 'Bangus',
      imagePath: 'assets/images/catches/bangus_1.jpg',
    ),
    _CarouselSlide(
      fishName: 'Tilapia',
      imagePath: 'assets/images/catches/tilapia_1.jpg',
    ),
    _CarouselSlide(
      fishName: 'Galunggong',
      imagePath: 'assets/images/catches/galunggong_1.jpg',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients ||
        index < 0 ||
        index >= _slides.length) {
      return;
    }

    if (MediaQuery.of(context).disableAnimations) {
      _pageController.jumpToPage(index);
      return;
    }

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedSlide = _slides[_selectedIndex];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final imageHeight = (constraints.maxWidth * 0.52)
                  .clamp(140.0, 190.0)
                  .toDouble();

              return SizedBox(
                height: imageHeight,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  allowImplicitScrolling: true,
                  onPageChanged: (index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];

                    return CatchPhoto(
                      path: slide.imagePath,
                      semanticLabel:
                          '${slide.fishName} marketplace banner',
                    );
                  },
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedSlide.fishName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_selectedIndex + 1} / ${_slides.length}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Explore your local fish market.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Previous banner',
                  color: AppColors.primary,
                  disabledColor: AppColors.disabledForeground,
                  onPressed: _selectedIndex == 0
                      ? null
                      : () => _goToPage(_selectedIndex - 1),
                  icon: const Icon(Icons.chevron_left),
                ),
                for (int index = 0; index < _slides.length; index++)
                  Semantics(
                    selected: index == _selectedIndex,
                    child: IconButton(
                      tooltip: 'Show ${_slides[index].fishName} banner',
                      onPressed: () => _goToPage(index),
                      icon: Icon(
                        Icons.circle,
                        size: index == _selectedIndex ? 10 : 7,
                        color: index == _selectedIndex
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: 'Next banner',
                  color: AppColors.primary,
                  disabledColor: AppColors.disabledForeground,
                  onPressed: _selectedIndex == _slides.length - 1
                      ? null
                      : () => _goToPage(_selectedIndex + 1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CarouselSlide {
  const _CarouselSlide({
    required this.fishName,
    required this.imagePath,
  });

  final String fishName;
  final String imagePath;
}