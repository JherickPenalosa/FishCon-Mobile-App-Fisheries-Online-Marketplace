import 'dart:async';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class MobileLanding extends StatefulWidget {
  const MobileLanding({super.key, required this.onStart});
  final VoidCallback onStart;
  @override
  State<MobileLanding> createState() => _MobileLandingState();
}

class _MobileLandingState extends State<MobileLanding> {
  static const photos = [
    'fishcon_hero',
    'fishcon_hero_2',
    'fishcon_hero_3',
    'fishcon_hero_4',
    'fishcon_hero_5',
  ];
  final _pages = PageController(initialPage: photos.length * 100);
  Timer? _timer;
  int _index = 0;
  bool _paused = false;
  bool _discovering = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (_paused || _discovering || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (_pages.hasClients && !_pages.position.isScrollingNotifier.value) {
        _pages.nextPage(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _discover() async {
    _discovering = true;
    _schedule();
    final start = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.fishColors.surface,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'From catch to pickup',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              for (final item in const [
                (
                  Icons.sailing_outlined,
                  'For fishermen',
                  'Share a catch with its price, available kilos and landing time.',
                ),
                (
                  Icons.shopping_basket_outlined,
                  'For buyers',
                  'Find fish nearby and request the amount you need.',
                ),
                (
                  Icons.forum_outlined,
                  'Meet at the landing',
                  'Confirm the order and message each other to arrange pickup.',
                ),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(item.$1, color: context.fishColors.primary),
                  title: Text(item.$2),
                  subtitle: Text(
                    item.$3,
                    style: TextStyle(color: context.fishColors.textSecondary),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Get Started'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    _discovering = false;
    if (start == true) {
      widget.onStart();
    } else {
      _schedule();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fishColors;
    final height = (MediaQuery.sizeOf(context).height * .47).clamp(
      230.0,
      410.0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, .67, 1],
                ).createShader(r),
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: (i) {
                    setState(() => _index = i % photos.length);
                    _schedule();
                  },
                  itemBuilder: (context, i) => Image.asset(
                    'assets/images/landing/${photos[i % photos.length]}.png',
                    cacheWidth: 1350,
                    alignment: Alignment.centerRight,
                    fit: BoxFit.cover,
                    semanticLabel:
                        'FishCon community photo ${i % photos.length + 1} of ${photos.length}',
                    errorBuilder: (_, _, _) => Icon(
                      Icons.sailing_outlined,
                      size: 80,
                      color: c.primary,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 24,
                right: 14,
                child: Row(
                  children: [
                    for (int i = 0; i < photos.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 6,
                        width: _index == i ? 24 : 6,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: _index == i
                              ? c.primary
                              : c.textSecondary.withValues(alpha: .6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    const Spacer(),
                    if (!MediaQuery.disableAnimationsOf(context))
                      IconButton(
                        tooltip: _paused ? 'Play slideshow' : 'Pause slideshow',
                        onPressed: () {
                          setState(() => _paused = !_paused);
                          _schedule();
                        },
                        icon: Icon(
                          _paused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                          color: c.textPrimary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  text: 'Fresh Catch.\n',
                  children: [
                    TextSpan(
                      text: 'Better Market.',
                      style: TextStyle(color: c.primary),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: (MediaQuery.sizeOf(context).width * .117).clamp(
                    32.0,
                    54.0,
                  ),
                  fontWeight: FontWeight.w800,
                  height: 1.06,
                  letterSpacing: -1.5,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Connect with local fishermen, find fresh seafood and arrange pickup in your community.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: widget.onStart,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                label: const Text('Get Started'),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _discover,
                icon: const Icon(Icons.explore_outlined, size: 20),
                label: const Text('Discover FishCon'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
