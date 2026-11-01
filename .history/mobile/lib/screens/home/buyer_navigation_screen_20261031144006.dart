import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../../models/catch_order.dart';
import '../../providers/auth_provider.dart';
import '../buyers/my_buyer_requests_screen.dart';
import '../marketplace/catch_details_screen.dart';
import '../orders/order_summary_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/profile_screen.dart';
import 'marketplace_home_screen.dart';

/// Buyer's three main navigation sections.
class BuyerNavigationScreen extends StatefulWidget {
  const BuyerNavigationScreen({
    super.key,
    this.onMessagesPressed,
    this.onMessageFisherman,
    this.onMessageParticipant,
    this.onViewQuestions,
  });

  final VoidCallback? onMessagesPressed;
  final ValueChanged<CatchListing>? onMessageFisherman;
  final ValueChanged<CatchOrder>? onMessageParticipant;
  final ValueChanged<CatchListing>? onViewQuestions;

  @override
  State<BuyerNavigationScreen> createState() =>
      _BuyerNavigationScreenState();
}

class _BuyerNavigationScreenState extends State<BuyerNavigationScreen> {
  int _selectedIndex = 0;

  // Mount sections when first visited, then preserve their state.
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

  void _openOrderSummary(CatchListing listing) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => OrderSummaryScreen(
          listingId: listing.id,
        ),
      ),
    );
  }

  void _openEditProfile() {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const EditProfileScreen(),
      ),
    );
  }

  void _openAttachedCatch(CatchListing listing) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (detailsContext) {
          return CatchDetailsScreen(
            listingId: listing.id,
            resolveFisherman: (fishermanId) {
              return detailsContext
                  .read<AuthProvider>()
                  .userById(fishermanId);
            },
            onOrder: _openOrderSummary,
            onMessage: widget.onMessageFisherman,
            onViewQuestions: widget.onViewQuestions,
          );
        },
      ),
    );
  }

  void _openMyBuyerRequests() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MyBuyerRequestsScreen(
          onCatchSelected: _openAttachedCatch,
        ),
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
          onOrder: _openOrderSummary,
          onMessage: widget.onMessageFisherman,
          onViewQuestions: widget.onViewQuestions,
        );

      case 1:
        return OrdersScreen(
          showBackButton: false,
          onMessageParticipant: widget.onMessageParticipant,
        );

      case 2:
        return ProfileScreen(
          onEditProfile: _openEditProfile,
          onBuyerRequestsPressed: _openMyBuyerRequests,
        );

      default:
        throw StateError('Unknown buyer navigation section: $index');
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
            for (int index = 0; index < 3; index++)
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
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'My Orders',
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