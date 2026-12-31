import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_navigation_controller.dart';
import '../../models/catch_listing.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/profile_screen.dart';
import 'marketplace_home_screen.dart';

/// Fisherman's main sections.
///
/// AccountShell now owns the bottom navigation and selected tab.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    required this.recordsBuilder,
    required this.buyersBuilder,
    this.onMessagesPressed,
    this.onRecordSelected,
    this.onOrder,
    this.onMessage,
    this.onEdit,
    this.onManageOrders,
    this.onViewQuestions,
  });

  final WidgetBuilder recordsBuilder;
  final WidgetBuilder buyersBuilder;

  final VoidCallback? onMessagesPressed;
  final ValueChanged<CatchListing>? onRecordSelected;

  final ValueChanged<CatchListing>? onOrder;
  final ValueChanged<CatchListing>? onMessage;
  final ValueChanged<CatchListing>? onEdit;
  final ValueChanged<CatchListing>? onManageOrders;
  final ValueChanged<CatchListing>? onViewQuestions;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  void _openEditProfile() {
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const EditProfileScreen()),
    );
  }

  Widget _section(int index, AccountNavigationController navigation) {
    if (!navigation.hasVisited(index)) {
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
        return Builder(builder: widget.recordsBuilder);

      case 2:
        return Builder(builder: widget.buyersBuilder);

      case 3:
        return ProfileScreen(
          onEditProfile: _openEditProfile,
          onRecordSelected: (listing) {
            navigation.selectTab(1);
            widget.onRecordSelected?.call(listing);
          },
        );

      default:
        throw StateError('Unknown navigation section: $index');
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<AccountNavigationController>();

    return WorkspaceTabs(
      index: navigation.selectedIndex,
      children: [
        for (int index = 0; index < 4; index++)
          TickerMode(
            enabled: index == navigation.selectedIndex,
            child: ExcludeFocus(
              excluding: index != navigation.selectedIndex,
              child: _section(index, navigation),
            ),
          ),
      ],
    );
  }
}
