import 'dart:async';

import 'landing_band.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Home introduction with a sliding photographic background.
class LandingHero extends StatefulWidget {
  const LandingHero({
    super.key,
    required this.onGetStartedPressed,
    this.onDiscoverPressed,
    this.backgroundImagePath,
    this.backgroundImagePaths = const [],
    this.autoplayEnabled = true,
  });

  final VoidCallback onGetStartedPressed;
  final VoidCallback? onDiscoverPressed;

  /// Keeps existing single-image callers working.
  final String? backgroundImagePath;

  /// Ordered asset paths. When nonempty, these replace the single image.
  final List<String> backgroundImagePaths;

  /// The parent can pause playback when this section is offscreen.
  final bool autoplayEnabled;

  @override
  State<LandingHero> createState() => _LandingHeroState();
}

class _LandingHeroState extends State<LandingHero>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _cycleDuration = Duration(seconds: 8);
  static const _slideDuration = Duration(milliseconds: 700);

  late final AnimationController _controller;
  late List<String> _paths;
  Timer? _timer;
  int _currentIndex = 0;
  int? _incomingIndex;
  bool _paused = false;
  bool _reduceMotion = false;
  bool _routeIsCurrent = true;
  bool _tickerEnabled = true;
  bool _appActive = true;

  List<String> _imagePaths() {
    final paths = widget.backgroundImagePaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList();
    if (paths.isNotEmpty) return List<String>.unmodifiable(paths);

    final single = widget.backgroundImagePath?.trim();
    return single == null || single.isEmpty ? const [] : [single];
  }

  @override
  void initState() {
    super.initState();
    _paths = _imagePaths();
    _controller = AnimationController(vsync: this, duration: _slideDuration)
      ..addStatusListener(_onAnimationStatus);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _appActive = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _routeIsCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _tickerEnabled = TickerMode.valuesOf(context).enabled;

    if (_reduceMotion && _incomingIndex != null) {
      _controller.stop();
      _currentIndex = _incomingIndex!;
      _incomingIndex = null;
      _controller.reset();
    }

    _precacheNext();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant LandingHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    final updated = _imagePaths();
    if (!listEquals(updated, _paths)) {
      _timer?.cancel();
      _timer = null;
      _controller.stop();
      _incomingIndex = null;
      _controller.reset();
      _paths = updated;
      _currentIndex = 0;
      _precacheNext();
    }
    _syncTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    _syncTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.removeStatusListener(_onAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  bool get _canAutoplay =>
      widget.autoplayEnabled &&
      _paths.length > 1 &&
      !_paused &&
      !_reduceMotion &&
      _routeIsCurrent &&
      _tickerEnabled &&
      _appActive &&
      _incomingIndex == null;

  void _syncTimer({Duration delay = _cycleDuration}) {
    if (!_canAutoplay) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (_timer?.isActive ?? false) return;
    _timer = Timer(delay, () {
      _timer = null;
      if (mounted && _canAutoplay) {
        _showSlide((_currentIndex + 1) % _paths.length);
      }
    });
  }

  void _precacheNext() {
    if (_paths.length < 2) return;
    final path = _paths[(_currentIndex + 1) % _paths.length];
    unawaited(
      precacheImage(AssetImage(path), context, onError: (error, stackTrace) {}),
    );
  }

  void _showSlide(int index) {
    if (_incomingIndex != null || index == _currentIndex) return;
    _timer?.cancel();
    _timer = null;

    if (_reduceMotion) {
      setState(() => _currentIndex = index);
      _precacheNext();
      return;
    }

    setState(() => _incomingIndex = index);
    _controller.forward(from: 0);
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    final incoming = _incomingIndex;
    if (incoming == null) return;
    setState(() {
      _currentIndex = incoming;
      _incomingIndex = null;
    });
    _controller.reset();
    _precacheNext();
    // Include the transition in the eight-second cycle.
    _syncTimer(delay: _cycleDuration - _slideDuration);
  }

  void _togglePaused() {
    setState(() => _paused = !_paused);
    _syncTimer();
  }

  Widget _photo(String path, {required bool isDesktop}) {
    final image = Image.asset(
      path,
      fit: isDesktop ? BoxFit.contain : BoxFit.cover,
      alignment: Alignment.centerRight,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => const SizedBox.expand(),
    );

    if (!isDesktop) return SizedBox.expand(child: image);

    // Preserve the full landscape photo and blend its left edge into the page.
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Colors.transparent, Colors.white, Colors.white],
                stops: [0, 0.28, 1],
              ).createShader(bounds),
              child: image,
            ),
          ),
        ),
      ],
    );
  }

  Widget _photos({required bool isDesktop}) {
    if (_paths.isEmpty) return const SizedBox.expand();
    final current = _photo(_paths[_currentIndex], isDesktop: isDesktop);
    final incomingIndex = _incomingIndex;
    if (incomingIndex == null) return current;
    final incoming = _photo(_paths[incomingIndex], isDesktop: isDesktop);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = Curves.easeInOutCubic.transform(_controller.value);
        return Stack(
          fit: StackFit.expand,
          children: [
            FractionalTranslation(
              translation: Offset(-progress, 0),
              child: current,
            ),
            FractionalTranslation(
              translation: Offset(1 - progress, 0),
              child: incoming,
            ),
          ],
        );
      },
    );
  }

  Widget _controls() {
    final selected = _incomingIndex ?? _currentIndex;
    return Wrap(
      spacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var index = 0; index < _paths.length; index++)
          Semantics(
            selected: index == selected,
            child: IconButton(
              tooltip: 'Show photo ${index + 1} of ${_paths.length}',
              onPressed: () => _showSlide(index),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: Container(
                width: index == selected ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: index == selected
                      ? context.landing.primary
                      : context.landing.textSecondary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        if (!_reduceMotion)
          IconButton(
            tooltip: _paused ? 'Play slideshow' : 'Pause slideshow',
            onPressed: _togglePaused,
            color: context.landing.textPrimary,
            icon: Icon(
              _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              size: 22,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 900;
        final horizontalPadding = width >= 1200
            ? 48.0
            : width >= 600
            ? 32.0
            : 20.0;
        final minimumHeight = (MediaQuery.sizeOf(context).height - 80)
            .clamp(560.0, 820.0)
            .toDouble();
        final headlineSize = (width * 0.055).clamp(36.0, 68.0).toDouble();

        return ClipRect(
          child: SizedBox(
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: context.landing.shore),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: _photos(isDesktop: isDesktop),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            context.landing.shore,
                            context.landing.sea.withValues(
                              alpha: isDesktop
                                  ? (context.landing.light ? 0.94 : .85)
                                  : .94,
                            ),
                            context.landing.sea.withValues(
                              alpha: isDesktop
                                  ? 0
                                  : context.landing.light
                                  ? 0.78
                                  : .7,
                            ),
                          ],
                          stops: [0, isDesktop ? 0.43 : .58, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                const ShoreFade(top: false),
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minimumHeight),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: isDesktop ? 64 : 48,
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1280),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isDesktop ? 560 : 640,
                            ),
                            child: _content(
                              headlineSize: headlineSize,
                              isDesktop: isDesktop,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _content({required double headlineSize, required bool isDesktop}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LOCAL CONNECTIONS, FRESH OPPORTUNITIES',
          style: TextStyle(
            color: context.landing.primary,
            fontSize: isDesktop ? 13 : 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: headlineSize,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                height: 1.08,
              ),
              children: [
                TextSpan(
                  text: 'Fresh Catch.\n',
                  style: TextStyle(color: context.landing.textPrimary),
                ),
                TextSpan(
                  text: 'Better Market.',
                  style: TextStyle(color: context.landing.primary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Connecting local fishermen and buyers in their communities, '
            'making it simpler to share catches, find fresh seafood, '
            'and request reservations.',
            style: TextStyle(
              color: context.landing.textPrimary,
              fontSize: isDesktop ? 18 : 16,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: widget.onGetStartedPressed,
              child: const Text('Get Started'),
            ),
            if (widget.onDiscoverPressed != null)
              OutlinedButton(
                onPressed: widget.onDiscoverPressed,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.landing.textPrimary,
                  side: BorderSide(color: context.landing.textSecondary),
                ),
                child: const Text('Discover FishCon'),
              ),
          ],
        ),
        const SizedBox(height: 36),
        const Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _AudienceLabel('For local fishermen'),
            _AudienceLabel('For everyday buyers'),
            _AudienceLabel('Built for community'),
          ],
        ),
        if (_paths.length > 1) ...[const SizedBox(height: 24), _controls()],
      ],
    );
  }
}

class _AudienceLabel extends StatelessWidget {
  const _AudienceLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.landing.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
    );
  }
}
