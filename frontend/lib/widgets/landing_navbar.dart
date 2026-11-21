import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'fishcon_brand.dart';

/// Public sections of the FishCon landing page.
enum LandingSection {
  home,
  about,
  features,
  howItWorks,
}

enum _NavbarAction {
  home,
  about,
  features,
  howItWorks,
  login,
  register,
}

/// Responsive navigation for the public landing page.
///
/// The parent supplies navigation and authentication actions.
/// Optional section links appear only when a callback is provided.
class LandingNavbar extends StatelessWidget {
  const LandingNavbar({
    super.key,
    required this.onHomePressed,
    required this.onLoginPressed,
    required this.onGetStartedPressed,
    this.selectedSection = LandingSection.home,
    this.onAboutPressed,
    this.onFeaturesPressed,
    this.onHowItWorksPressed,
  });

  final VoidCallback onHomePressed;
  final VoidCallback onLoginPressed;
  final VoidCallback onGetStartedPressed;

  final LandingSection selectedSection;
  final VoidCallback? onAboutPressed;
  final VoidCallback? onFeaturesPressed;
  final VoidCallback? onHowItWorksPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navbarBackground,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.divider),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScale =
                  MediaQuery.textScalerOf(context).scale(16) / 16;

              final useDesktopLayout =
                  constraints.maxWidth >= 900 * textScale;

              final horizontalPadding =
                  constraints.maxWidth >= 1200 ? 48.0 : 16.0;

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
                        ? _desktopNavigation()
                        : _compactNavigation(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _desktopNavigation() {
    return Row(
      children: [
        FishConBrand(
          fontSize: 28,
          onTap: onHomePressed,
        ),
        const Spacer(),
        _sectionLink(
          'Home',
          LandingSection.home,
          onHomePressed,
        ),
        if (onAboutPressed != null)
          _sectionLink(
            'About',
            LandingSection.about,
            onAboutPressed!,
          ),
        if (onFeaturesPressed != null)
          _sectionLink(
            'Features',
            LandingSection.features,
            onFeaturesPressed!,
          ),
        if (onHowItWorksPressed != null)
          _sectionLink(
            'How It Works',
            LandingSection.howItWorks,
            onHowItWorksPressed!,
          ),
        const SizedBox(width: 24),
        TextButton(
          onPressed: onLoginPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
          ),
          child: const Text('Log In'),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: onGetStartedPressed,
          child: const Text('Get Started'),
        ),
      ],
    );
  }

  Widget _compactNavigation() {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: FishConBrand(
                fontSize: 26,
                onTap: onHomePressed,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        PopupMenuButton<_NavbarAction>(
          tooltip: 'Open navigation menu',
          icon: const Icon(
            Icons.menu,
            color: AppColors.textPrimary,
          ),
          color: AppColors.surface,
          position: PopupMenuPosition.under,
          onSelected: _handleMenuSelection,
          itemBuilder: (_) => [
            _menuSectionItem(
              'Home',
              _NavbarAction.home,
              LandingSection.home,
            ),
            if (onAboutPressed != null)
              _menuSectionItem(
                'About',
                _NavbarAction.about,
                LandingSection.about,
              ),
            if (onFeaturesPressed != null)
              _menuSectionItem(
                'Features',
                _NavbarAction.features,
                LandingSection.features,
              ),
            if (onHowItWorksPressed != null)
              _menuSectionItem(
                'How It Works',
                _NavbarAction.howItWorks,
                LandingSection.howItWorks,
              ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: _NavbarAction.login,
              child: Text('Log In'),
            ),
            const PopupMenuItem(
              value: _NavbarAction.register,
              child: Text(
                'Get Started',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionLink(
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
          foregroundColor: isSelected
              ? AppColors.primary
              : AppColors.textSecondary,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  PopupMenuItem<_NavbarAction> _menuSectionItem(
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
                ? AppColors.primary
                : AppColors.textPrimary,
            fontWeight: isSelected
                ? FontWeight.w700
                : FontWeight.w400,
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
      case _NavbarAction.login:
        onLoginPressed();
        return;
      case _NavbarAction.register:
        onGetStartedPressed();
        return;
    }
  }
}