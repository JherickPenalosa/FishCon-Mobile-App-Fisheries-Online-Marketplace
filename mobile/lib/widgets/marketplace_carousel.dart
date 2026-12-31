import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'catch_photo.dart';

/// Six independent marketplace banners with manual swipe navigation.
class MarketplaceCarousel extends StatefulWidget {
  const MarketplaceCarousel({super.key, this.autoplay = false});
  final bool autoplay;

  @override
  State<MarketplaceCarousel> createState() => _MarketplaceCarouselState();
}

class _MarketplaceCarouselState extends State<MarketplaceCarousel> {
  final _pages = PageController();
  Timer? _timer;
  bool _paused = false;
  void _schedule() {
    _timer?.cancel();
    if (!widget.autoplay ||
        _paused ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    _timer = Timer(const Duration(seconds: 8), () {
      if (_pages.hasClients &&
          !_pages.position.isScrollingNotifier.value &&
          ModalRoute.of(context)?.isCurrent == true) {
        _move(1);
      } else {
        _schedule();
      }
    });
  }

  void _move(int delta) {
    final target = (_selectedIndex + delta) % _bannerPaths.length;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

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
            .clamp(120.0, widget.autoplay ? 340.0 : 180.0)
            .toDouble();

        return Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: context.fishColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.fishColors.border),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _pages,
                itemCount: _bannerPaths.length,
                onPageChanged: (index) {
                  setState(() {
                    _selectedIndex = index;
                    _schedule();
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
              if (widget.autoplay)
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Material(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                    child: Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Previous banner',
                          onPressed: () => _move(-1),
                          icon: const Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                          ),
                        ),
                        if (!MediaQuery.disableAnimationsOf(context))
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: _paused ? 'Play banners' : 'Pause banners',
                            onPressed: () {
                              setState(() => _paused = !_paused);
                              _schedule();
                            },
                            icon: Icon(
                              _paused ? Icons.play_arrow : Icons.pause,
                              size: 17,
                              color: Colors.white,
                            ),
                          ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Next banner',
                          onPressed: () => _move(1),
                          icon: const Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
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
