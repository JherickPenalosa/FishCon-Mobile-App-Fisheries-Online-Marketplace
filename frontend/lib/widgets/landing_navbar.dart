import 'package:provider/provider.dart';

import '../theme/landing_preference.dart';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'fishcon_brand.dart';

/// Public sections of the FishCon landing page.
enum LandingSection { home, about, features, howItWorks }

enum _NavbarAction { home, about, features, howItWorks }

/// Responsive navigation for the public landing page.
///
/// The parent supplies navigation and authentication actions.
/// Optional section links appear only when a callback is provided.
class LandingNavbar extends StatelessWidget {
  const LandingNavbar({
    super.key,
    required this.onHomePressed,
    required this.onLoginPressed,
    this.selectedSection = LandingSection.home,
    this.onAboutPressed,
    this.onFeaturesPressed,
    this.onHowItWorksPressed,
  });

  final VoidCallback onHomePressed;
  final VoidCallback onLoginPressed;

  final LandingSection selectedSection;
  final VoidCallback? onAboutPressed;
  final VoidCallback? onFeaturesPressed;
  final VoidCallback? onHowItWorksPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.landing.navbarBackground,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.landing.divider)),
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

              final useDesktopLayout =
                  constraints.maxWidth >=
                  1000 * textScale.clamp(1.0, double.infinity);

              final horizontalPadding = constraints.maxWidth >= 1200
                  ? 48.0
                  : 16.0;

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 8,
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1280,
                      minHeight: 64,
                    ),
                    child: useDesktopLayout
                        ? _desktopNavigation(context)
                        : _compactNavigation(context),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _themeSwitch(BuildContext context) {
    final light = context.landing.light;
    return IconButton(
      tooltip: light ? 'Switch to dark mode' : 'Switch to light mode',
      onPressed: context.read<LandingPreference>().toggle,
      icon: Icon(
        light ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
        color: context.landing.aqua,
      ),
    );
  }

  Widget _desktopNavigation(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FishConBrand(fontSize: 28, onTap: onHomePressed),
          ),
        ),
        _sectionLink(context, 'Home', LandingSection.home, onHomePressed),
        if (onAboutPressed != null)
          _sectionLink(context, 'About', LandingSection.about, onAboutPressed!),
        if (onFeaturesPressed != null)
          _sectionLink(
            context,
            'Features',
            LandingSection.features,
            onFeaturesPressed!,
          ),
        if (onHowItWorksPressed != null)
          _sectionLink(
            context,
            'How It Works',
            LandingSection.howItWorks,
            onHowItWorksPressed!,
          ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _themeSwitch(context),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: onLoginPressed,
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Log In'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _compactNavigation(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: FishConBrand(fontSize: 26, onTap: onHomePressed),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _themeSwitch(context),
        FilledButton(onPressed: onLoginPressed, child: const Text('Log In')),
        PopupMenuButton<_NavbarAction>(
          tooltip: 'Open navigation menu',
          icon: Icon(Icons.menu, color: context.landing.textPrimary),
          color: context.landing.surface,
          position: PopupMenuPosition.under,
          onSelected: _handleMenuSelection,
          itemBuilder: (_) => [
            _menuSectionItem(
              context,
              'Home',
              _NavbarAction.home,
              LandingSection.home,
            ),
            if (onAboutPressed != null)
              _menuSectionItem(
                context,
                'About',
                _NavbarAction.about,
                LandingSection.about,
              ),
            if (onFeaturesPressed != null)
              _menuSectionItem(
                context,
                'Features',
                _NavbarAction.features,
                LandingSection.features,
              ),
            if (onHowItWorksPressed != null)
              _menuSectionItem(
                context,
                'How It Works',
                _NavbarAction.howItWorks,
                LandingSection.howItWorks,
              ),
          ],
        ),
      ],
    );
  }

  Widget _sectionLink(
    BuildContext context,
    String label,
    LandingSection section,
    VoidCallback onPressed,
  ) {
    final isSelected = selectedSection == section;

    return Semantics(
      selected: isSelected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: isSelected
              ? context.landing.selectedBackground
              : null,
          overlayColor: context.landing.aqua,
          foregroundColor: isSelected
              ? context.landing.aqua
              : context.landing.textSecondary,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  PopupMenuItem<_NavbarAction> _menuSectionItem(
    BuildContext context,
    String label,
    _NavbarAction action,
    LandingSection section,
  ) {
    final isSelected = selectedSection == section;

    return PopupMenuItem<_NavbarAction>(
      value: action,
      child: Semantics(
        selected: isSelected,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? context.landing.primary
                : context.landing.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  void _handleMenuSelection(_NavbarAction action) {
    switch (action) {
      case _NavbarAction.home:
        onHomePressed();
        return;
      case _NavbarAction.about:
        onAboutPressed?.call();
        return;
      case _NavbarAction.features:
        onFeaturesPressed?.call();
        return;
      case _NavbarAction.howItWorks:
        onHowItWorksPressed?.call();
        return;
    }
  }
}
