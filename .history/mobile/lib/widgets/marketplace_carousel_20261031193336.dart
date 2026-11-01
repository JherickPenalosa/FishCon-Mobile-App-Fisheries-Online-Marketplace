import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'catch_photo.dart';

/// Six independent marketplace banners with manual swipe navigation.
class MarketplaceCarousel extends StatefulWidget {
  const MarketplaceCarousel({super.key});

  @override
  State<MarketplaceCarousel> createState() =>
      _MarketplaceCarouselState();
}

class _MarketplaceCarouselState extends State<MarketplaceCarousel> {
  int _selectedIndex = 0;

  static const List<String> _bannerPaths = [
    'assets/images/marketplace/banner_1.jpg',
    'assets/images/marketplace/banner_2.jpg',
    'assets/images/marketplace/banner_3.jpg',
    'assets/images/marketplace/banner_4.jpg',
    'assets/images/marketplace/banner_5.jpg',
    'assets/images/marketplace/banner_6.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = (constraints.maxWidth * 7 / 16)
            .clamp(120.0, 180.0)
            .toDouble();

        return Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                itemCount: _bannerPaths.length,
                onPageChanged: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return CatchPhoto(
                    path: _bannerPaths[index],
                    // Preserve text and artwork in designed banners.
                    fit: BoxFit.contain,
                    semanticLabel:
                        'Marketplace banner ${index + 1} of '
                        '${_bannerPaths.length}',
                  );
                },
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.headerEnd,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_selectedIndex + 1} / ${_bannerPaths.length}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}