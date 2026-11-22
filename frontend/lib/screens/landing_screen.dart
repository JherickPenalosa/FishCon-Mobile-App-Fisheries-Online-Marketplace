import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth/auth_dialog.dart';
import '../widgets/landing_about.dart';
import '../widgets/landing_features.dart';
import '../widgets/landing_footer.dart';
import '../widgets/landing_hero.dart';
import '../widgets/landing_how_it_works.dart';
import '../widgets/landing_navbar.dart';

/// Public landing page with section navigation and shared authentication.
class LandingScreen extends StatefulWidget {
  const LandingScreen({
    super.key,
    required this.authProvider,
    this.heroImagePath,
    this.onAuthenticated,
  });

  /// Owned by the app so registered accounts survive rebuilding this screen.
  final AuthProvider authProvider;

  /// Optional replacement for the first carousel photo.
  final String? heroImagePath;

  /// Can later open the appropriate workspace for the logged-in role.
  /// When omitted, this screen shows an account confirmation with logout.
  final ValueChanged<AppUser>? onAuthenticated;

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _scrollController = ScrollController();
  final _viewportKey = GlobalKey();
  final _heroKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _featuresKey = GlobalKey();
  final _howItWorksKey = GlobalKey();

  LandingSection _selectedSection = LandingSection.home;
  bool _authDialogOpen = false;
  bool _sectionCheckScheduled = false;
  bool _heroVisible = true;

  List<String> get _heroImagePaths {
    final firstImage = widget.heroImagePath?.trim();
    return [
      firstImage == null || firstImage.isEmpty
          ? 'assets/images/landing/fishcon_hero.png'
          : firstImage,
      'assets/images/landing/fishcon_hero_2.png',
      'assets/images/landing/fishcon_hero_3.png',
      'assets/images/landing/fishcon_hero_4.png',
      'assets/images/landing/fishcon_hero_5.png',
    ];
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scheduleSectionCheck);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scheduleSectionCheck);
    _scrollController.dispose();
    super.dispose();
  }

  /// Reads a section’s position below the fixed navbar.
  double? _sectionTopInViewport(GlobalKey key) {
    final sectionBox = key.currentContext?.findRenderObject();
    final viewportBox = _viewportKey.currentContext?.findRenderObject();

    if (sectionBox is! RenderBox ||
        viewportBox is! RenderBox ||
        !sectionBox.hasSize ||
        !viewportBox.hasSize) {
      return null;
    }

    return sectionBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
  }

  void _scheduleSectionCheck() {
    if (_sectionCheckScheduled) return;
    _sectionCheckScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sectionCheckScheduled = false;
      if (mounted) _updateSelectedSection();
    });
  }

  /// Pause autoplay only when the hero is fully outside the scroll viewport.
  void _updateHeroVisibility() {
    final heroBox = _heroKey.currentContext?.findRenderObject();
    final viewportBox = _viewportKey.currentContext?.findRenderObject();

    if (heroBox is! RenderBox ||
        viewportBox is! RenderBox ||
        !heroBox.hasSize ||
        !viewportBox.hasSize) {
      return;
    }

    final heroTop =
        heroBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
    final heroBottom = heroTop + heroBox.size.height;
    final visible = heroTop < viewportBox.size.height && heroBottom > 0;

    if (_heroVisible != visible) {
      setState(() => _heroVisible = visible);
    }
  }

  void _updateSelectedSection() {
    _updateHeroVisibility();
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;

    if (position.pixels <= position.minScrollExtent + 1) {
      _selectSection(LandingSection.home);
      return;
    }

    final aboutTop = _sectionTopInViewport(_aboutKey);
    final featuresTop = _sectionTopInViewport(_featuresKey);
    final howItWorksTop = _sectionTopInViewport(_howItWorksKey);
    final threshold = position.viewportDimension * 0.4;
    var section = LandingSection.home;

    if (aboutTop != null && aboutTop <= threshold) {
      section = LandingSection.about;
    }
    if (featuresTop != null && featuresTop <= threshold) {
      section = LandingSection.features;
    }

    if (howItWorksTop != null && howItWorksTop <= threshold) {
      section = LandingSection.howItWorks;
    }

    // Keep How It Works active near the page bottom and footer.
    if (position.extentAfter <= 1 &&
        howItWorksTop != null &&
        howItWorksTop < position.viewportDimension) {
      section = LandingSection.howItWorks;
    }

    _selectSection(section);
  }

  void _selectSection(LandingSection section) {
    if (_selectedSection == section) return;
    setState(() => _selectedSection = section);
  }

  void _scrollTo(double offset) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final target = offset
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();

    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollController.jumpTo(target);
    } else {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
    _scheduleSectionCheck();
  }

  void _goHome() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.maxScrollExtent <= 0) {
      _selectSection(LandingSection.home);
    }
    _scrollTo(0);
  }

  void _goToSection(GlobalKey key, LandingSection section) {
    if (!_scrollController.hasClients) return;
    final sectionTop = _sectionTopInViewport(key);
    if (sectionTop == null) return;

    if (_scrollController.position.maxScrollExtent <= 0) {
      _selectSection(section);
    }
    _scrollTo(_scrollController.offset + sectionTop);
  }

  void _goAbout() => _goToSection(_aboutKey, LandingSection.about);

  void _goFeatures() => _goToSection(_featuresKey, LandingSection.features);

  void _goHowItWorks() =>
      _goToSection(_howItWorksKey, LandingSection.howItWorks);

  Future<void> _openAuth(AuthDialogMode mode) async {
    if (!mounted || _authDialogOpen) return;
    setState(() => _authDialogOpen = true);

    try {
      var user = widget.authProvider.currentUser;

      if (user == null) {
        final loggedIn = await AuthDialog.show(
          context: context,
          authProvider: widget.authProvider,
          initialMode: mode,
        );

        if (!mounted || !loggedIn) return;
        user = widget.authProvider.currentUser;
      }

      if (!mounted || user == null) return;

      final onAuthenticated = widget.onAuthenticated;
      if (onAuthenticated != null) {
        onAuthenticated(user);
      } else {
        await _showAccountConfirmation(user);
      }
    } finally {
      if (mounted) {
        setState(() => _authDialogOpen = false);
      }
    }
  }

  Future<void> _showAccountConfirmation(AppUser user) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('You’re logged in'),
        content: Text('${user.fullName}\n${user.role.label}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Done'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (!mounted || shouldLogout != true) return;

    widget.authProvider.logout();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('You’ve logged out.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    _scheduleSectionCheck();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          LandingNavbar(
            selectedSection: _selectedSection,
            onHomePressed: _goHome,
            onAboutPressed: _goAbout,
            onFeaturesPressed: _goFeatures,
            onHowItWorksPressed: _goHowItWorks,
            onLoginPressed: () => _openAuth(AuthDialogMode.login),
            onGetStartedPressed: () => _openAuth(AuthDialogMode.register),
          ),
          Expanded(
            child: SizedBox.expand(
              key: _viewportKey,
              child: Scrollbar(
                controller: _scrollController,
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (_) {
                    _scheduleSectionCheck();
                    return false;
                  },
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    primary: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          key: _heroKey,
                          width: double.infinity,
                          child: LandingHero(
                            backgroundImagePaths: _heroImagePaths,
                            autoplayEnabled: _heroVisible && !_authDialogOpen,
                            onGetStartedPressed: () =>
                                _openAuth(AuthDialogMode.register),
                            onDiscoverPressed: _goAbout,
                          ),
                        ),
                        SizedBox(
                          key: _aboutKey,
                          width: double.infinity,
                          child: const LandingAbout(),
                        ),
                        SizedBox(
                          key: _featuresKey,
                          width: double.infinity,
                          child: const LandingFeatures(),
                        ),
                        SizedBox(
                          key: _howItWorksKey,
                          width: double.infinity,
                          child: LandingHowItWorks(
                            onGetStartedPressed: () =>
                                _openAuth(AuthDialogMode.register),
                          ),
                        ),
                        LandingFooter(
                          onHomePressed: _goHome,
                          onAboutPressed: _goAbout,
                          onFeaturesPressed: _goFeatures,
                          onHowItWorksPressed: _goHowItWorks,
                          onLoginPressed: () =>
                              _openAuth(AuthDialogMode.login),
                          onGetStartedPressed: () =>
                              _openAuth(AuthDialogMode.register),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}