import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

/// Tracks the main navigation section for one account shell.
///
/// Routing and unsaved-change confirmation remain the shell's responsibility.
class AccountNavigationController extends ChangeNotifier {
  AccountNavigationController({
    required this.role,
  });

  final UserRole role;

  int _selectedIndex = 0;
  final Set<int> _visitedSections = {0};

  int get selectedIndex => _selectedIndex;

  /// Fisherman: Home, My Records, Buyers, Profile.
  /// Buyer: Home, My Orders, Profile.
  int get tabCount {
    return switch (role) {
      UserRole.fisherman => 4,
      UserRole.buyer => 3,
    };
  }

  bool get isHomeSelected => _selectedIndex == 0;

  Set<int> get visitedSections {
    return Set<int>.unmodifiable(_visitedSections);
  }

  bool hasVisited(int index) {
    _validateIndex(index);
    return _visitedSections.contains(index);
  }

  /// Returns true when the selected section changes.
  ///
  /// The shell should resolve any open detail pages or unfinished forms
  /// before calling this method.
  bool selectTab(int index) {
    _validateIndex(index);

    if (_selectedIndex == index) {
      return false;
    }

    _selectedIndex = index;
    _visitedSections.add(index);

    notifyListeners();
    return true;
  }

  bool selectHome() {
    return selectTab(0);
  }

  void _validateIndex(int index) {
    if (index < 0 || index >= tabCount) {
      throw RangeError.range(
        index,
        0,
        tabCount - 1,
        'index',
        'Invalid navigation section for ${role.label}.',
      );
    }
  }
}