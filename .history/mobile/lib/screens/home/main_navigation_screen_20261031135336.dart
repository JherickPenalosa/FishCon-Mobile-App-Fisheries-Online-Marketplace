import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/profile_screen.dart';
import 'marketplace_home_screen.dart';

/// Fisherman's four main navigation sections.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    required this.recordsBuilder,
    required this.buyersBuilder,
    this.onMessagesPressed,
    this.onOrder,
    this.onMessage,
    this.onEdit,
    this.onManageOrders,
    this.onViewQuestions,
  });

  final WidgetBuilder recordsBuilder;
  final WidgetBuilder buyersBuilder;

  final VoidCallback? onMessagesPressed;

  final ValueChanged<CatchListing>? onOrder;
  final ValueChanged<CatchListing>? onMessage;
  final ValueChanged<CatchListing>? onEdit;
  final ValueChanged<CatchListing>? onManageOrders;
  final ValueChanged<CatchListing>? onViewQuestions;

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Sections are mounted when first visited and retained afterward.
  final Set<int> _visitedSections = {0};

  void _selectSection(int index) {
    if (index == _selectedIndex) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _selectedIndex = index;
      _visitedSections.add(index);
    });
  }

  void _openEditProfile() {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const EditProfileScreen(),
      ),
    );
  }

  Widget _section(int index) {
    if (!_visitedSections.contains(index)) {
      return const SizedBox.shrink();
    }

    switch (index) {
      case 0:
        return MarketplaceHomeScreen(
          onMessagesPressed: widget.onMessagesPressed,
          onOrder: widget.onOrder,
          onMessage: widget.onMessage,
          onEdit: widget.onEdit,
          onManageOrders: widget.onManageOrders,
          onViewQuestions: widget.onViewQuestions,
        );

      case 1:
        return Builder(
          builder: widget.recordsBuilder,
        );

      case 2:
        return Builder(
          builder: widget.buyersBuilder,
        );

      case 3:
        return ProfileScreen(
          onEditProfile: _openEditProfile,
        );

      default:
        throw StateError('Unknown navigation section: $index');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Device Back returns to Home before leaving the main interface.
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIndex != 0) {
          _selectSection(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            for (int index = 0; index < 4; index++)
              TickerMode(
                enabled: index == _selectedIndex,
                child: _section(index),
              ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppColors.border,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _selectSection,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.background,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textMuted,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
            showSelectedLabels: true,
            showUnselectedLabels: true,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.list_alt_outlined),
                activeIcon: Icon(Icons.list_alt),
                label: 'My Records',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                activeIcon: Icon(Icons.people),
                label: 'Buyers',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}